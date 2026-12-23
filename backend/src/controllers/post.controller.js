const prisma = require('../config/db');
const { uploadToCloudinary, deleteFromCloudinary } = require('../services/cloudinary.service');
const { findOrCreateLocation } = require('../services/geo.service');
const { isText, isUuid, parseCoordinates } = require('../utils/validators');

const storedFields = {
  user: { select: { id: true, username: true, avatar_url: true } },
  location: { select: { id: true, name: true, latitude: true, longitude: true } },
};

/** Hapus file yang tidak jadi dipakai; gagal menghapus tidak menggagalkan request. */
const discard = (publicId) =>
  deleteFromCloudinary(publicId).catch((err) =>
    console.error('File yatim di Cloudinary:', publicId, err.message)
  );

/**
 * Jawab dengan foto yang sudah tersimpan di bawah id ini.
 * @returns {Promise<boolean>} false kalau id itu belum dipakai
 */
const answerStored = async (id, req, res) => {
  const post = await prisma.post.findUnique({ where: { id }, include: storedFields });
  if (!post) return false;
  if (post.user_id === req.user.id) res.json(post);
  else res.status(409).json({ error: 'ID sudah digunakan' });
  return true;
};

/**
 * POST /api/posts
 * Upload foto + auto-detect/create lokasi
 */
const createPost = async (req, res, next) => {
  // File yang sudah di Cloudinary tapi belum tercatat di DB.
  let unsaved = null;
  const { id } = req.body ?? {};

  try {
    if (!req.file) {
      return res.status(400).json({ error: 'File foto wajib diupload' });
    }

    const { latitude, longitude, caption, taken_at, location_name } = req.body;

    // Semua diperiksa sebelum upload, supaya tidak ada foto yatim di Cloudinary.
    const point = parseCoordinates(latitude, longitude);
    if (!point) {
      return res.status(400).json({ error: 'Koordinat (latitude, longitude) wajib diisi' });
    }
    const takenAt = taken_at ? new Date(taken_at) : null;
    if (takenAt && Number.isNaN(takenAt.getTime())) {
      return res.status(400).json({ error: 'Tanggal foto tidak valid' });
    }
    if (location_name && !isText(location_name, 255)) {
      return res.status(400).json({ error: 'Nama tempat maksimal 255 karakter' });
    }
    if (caption && !isText(caption, 1000)) {
      return res.status(400).json({ error: 'Keterangan maksimal 1.000 karakter' });
    }
    // Id dibuat aplikasi sekali per foto, supaya kiriman ulang setelah koneksi
    // putus tidak menjadi foto kedua.
    if (id !== undefined && !isUuid(id)) {
      return res.status(400).json({ error: 'ID tidak valid' });
    }
    if (id && (await answerStored(id, req, res))) return undefined;

    // 1. Upload ke Cloudinary
    let uploadResult;
    try {
      uploadResult = await uploadToCloudinary(req.file.buffer);
    } catch (cloudinaryErr) {
      console.error('Cloudinary Error:', cloudinaryErr);
      return res.status(500).json({ error: 'Gagal mengupload foto, coba lagi' });
    }

    unsaved = uploadResult.public_id;

    // Pengirim sudah membatalkan atau putus: jangan terbitkan fotonya.
    if (req.socket.destroyed) {
      await discard(unsaved);
      return undefined;
    }

    // 2. Find or create lokasi
    const location = await findOrCreateLocation(
      point.lat,
      point.lng,
      location_name || 'Lokasi Baru'
    );

    // 3. Simpan post dan tambah post_count, keduanya atau tidak sama sekali
    const create = prisma.post.create({
      data: {
        id,
        user_id: req.user.id,
        location_id: location.id,
        media_url: uploadResult.url,
        media_type: req.file.mimetype.startsWith('image/') ? 'photo' : 'video',
        caption: caption || null,
        taken_at: takenAt,
      },
      include: storedFields,
    });

    const count = prisma.location.update({
      where: { id: location.id },
      data: { post_count: { increment: 1 } },
    });
    const [post] = await prisma.$transaction([create, count]);
    unsaved = null;

    res.status(201).json(post);
  } catch (err) {
    if (unsaved) await discard(unsaved);
    try {
      // Kiriman yang sama selesai lebih dulu.
      if (id && err.code === 'P2002' && (await answerStored(id, req, res))) return undefined;
    } catch (lookupErr) {
      return next(lookupErr);
    }
    next(err);
  }
};

/**
 * Syarat "setelah foto ini" untuk urutan feed: tanggal terbaru dulu, tanpa tanggal di akhir.
 * Ditulis sendiri karena `cursor` Prisma pada kolom nullable membaca semua baris tanpa LIMIT.
 */
const afterPost = ({ id, taken_at }) =>
  taken_at
    ? { OR: [{ taken_at: { lt: taken_at } }, { taken_at, id: { lt: id } }, { taken_at: null }] }
    : { taken_at: null, id: { lt: id } };

/**
 * GET /api/posts?location_id=&cursor=&limit=
 * Feed per lokasi, cursor pagination (terbaru dulu)
 */
const getPostsByLocation = async (req, res, next) => {
  try {
    const { location_id, cursor, limit } = req.query;

    if (!location_id) {
      return res.status(400).json({ error: 'location_id wajib diisi' });
    }

    const asked = Number.parseInt(limit, 10);
    const take = Number.isNaN(asked) ? 20 : Math.min(Math.max(asked, 1), 100);
    let where = { location_id };

    if (cursor) {
      const last = await prisma.post.findUnique({
        where: { id: cursor },
        select: { id: true, taken_at: true, location_id: true },
      });
      if (last?.location_id !== location_id) {
        return res.json({ data: [], nextCursor: null, hasMore: false });
      }
      where = { location_id, ...afterPost(last) };
    }

    const posts = await prisma.post.findMany({
      where,
      take: take + 1, // ambil 1 lebih untuk cek hasMore
      // Foto tanpa tanggal di akhir; id membuat urutan tetap antar halaman.
      orderBy: [{ taken_at: { sort: 'desc', nulls: 'last' } }, { id: 'desc' }],
      include: {
        user: { select: { id: true, username: true, avatar_url: true } },
        _count: { select: { comments: true } },
      },
    });

    const hasMore = posts.length > take;
    const data = hasMore ? posts.slice(0, take) : posts;
    const nextCursor = hasMore ? data[data.length - 1].id : null;

    res.json({
      data,
      nextCursor,
      hasMore,
    });
  } catch (err) {
    next(err);
  }
};

/**
 * GET /api/posts/:id
 */
const getPostDetail = async (req, res, next) => {
  try {
    const post = await prisma.post.findUnique({
      where: { id: req.params.id },
      include: {
        user: { select: { id: true, username: true, avatar_url: true } },
        location: { select: { id: true, name: true, latitude: true, longitude: true } },
        comments: {
          orderBy: { created_at: 'desc' },
          take: 10,
          include: {
            user: { select: { id: true, username: true, avatar_url: true } },
          },
        },
        _count: { select: { comments: true } },
      },
    });

    if (!post) {
      return res.status(404).json({ error: 'Post tidak ditemukan' });
    }

    res.json(post);
  } catch (err) {
    next(err);
  }
};

/**
 * DELETE /api/posts/:id
 */
const deletePost = async (req, res, next) => {
  try {
    const post = await prisma.post.findUnique({
      where: { id: req.params.id },
    });

    if (!post) {
      return res.status(404).json({ error: 'Post tidak ditemukan' });
    }

    if (post.user_id !== req.user.id) {
      return res.status(403).json({ error: 'Tidak diizinkan menghapus post ini' });
    }

    // Hapus dari Cloudinary (extract public_id dari URL)
    const urlParts = post.media_url.split('/');
    const publicId = urlParts.slice(-2).join('/').replace(/\.[^.]+$/, '');
    await deleteFromCloudinary(publicId);

    // Hapus post & decrement counter
    await prisma.$transaction([
      prisma.post.delete({ where: { id: req.params.id } }),
      prisma.location.update({
        where: { id: post.location_id },
        data: { post_count: { decrement: 1 } },
      }),
    ]);

    res.json({ message: 'Post berhasil dihapus' });
  } catch (err) {
    next(err);
  }
};

module.exports = { createPost, getPostsByLocation, getPostDetail, deletePost };
