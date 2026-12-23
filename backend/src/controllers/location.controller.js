const geoService = require('../services/geo.service');
const prisma = require('../config/db');
const { isText, parseCoordinates } = require('../utils/validators');

const MAX_RADIUS_METER = 50000; // 50km radius as per TDD

// GET /api/locations?lat=&lng=&radius=
const getNearbyLocations = async (req, res, next) => {
  try {
    const point = parseCoordinates(req.query.lat, req.query.lng);
    if (!point) {
      return res.status(400).json({ error: 'Latitude dan Longitude wajib diisi' });
    }
    const { lat, lng } = point;

    const radius = req.query.radius === undefined ? 5000 : Number(req.query.radius); // default 5km
    if (!(radius > 0)) {
      return res.status(400).json({ error: 'Radius tidak valid' });
    }
    const radiusMeter = Math.min(radius, MAX_RADIUS_METER);

    // Pencarian radius PostGIS. 50 tempat terdekat dipilih dulu, baru dicari
    // sampul dan rentang tahunnya.
    const locations = await prisma.$queryRaw`
      WITH near AS (
        SELECT l.id, ST_Distance(l.coordinates, ST_MakePoint(${lng}, ${lat})::geography) AS distance
        FROM locations l
        WHERE ST_DWithin(l.coordinates, ST_MakePoint(${lng}, ${lat})::geography, ${radiusMeter})
        ORDER BY distance ASC, l.id
        LIMIT 50
      )
      SELECT ${geoService.placeColumns}, near.distance
      FROM near
      JOIN locations l ON l.id = near.id
      ${geoService.placeJoins}
      ORDER BY near.distance ASC, l.id;
    `;

    res.json(locations);
  } catch (error) {
    next(error);
  }
};

// GET /api/locations/:id
const getLocationDetail = async (req, res, next) => {
  try {
    const { id } = req.params;
    const location = await geoService.getLocationById(id);

    if (!location) {
      return res.status(404).json({ error: 'Lokasi tidak ditemukan' });
    }

    res.json(location);
  } catch (error) {
    next(error);
  }
};

// GET /api/locations/trending?lat=&lng=
const getTrendingLocations = async (req, res, next) => {
  try {
    const point = parseCoordinates(req.query.lat, req.query.lng);
    if (!point) {
      return res.status(400).json({ error: 'Latitude dan Longitude wajib diisi' });
    }
    const { lat, lng } = point;

    // Foto baru terbanyak dalam 7 hari terakhir, lalu foto terbanyak. Tempat
    // tanpa foto baru tetap ikut (recent_posts = 0), supaya daftar tidak kosong
    // saat minggu sepi. Peringkat dihitung dulu; sampul dan rentang tahun hanya
    // dicari untuk 20 tempat yang terpilih.
    // ::int karena COUNT adalah bigint, dan JSON.stringify melempar error untuk
    // BigInt. uploaded_at disimpan UTC tanpa zona waktu.
    const locations = await prisma.$queryRaw`
      WITH ranked AS (
        SELECT l.id, recent.total AS recent_posts,
               ST_Distance(l.coordinates, ST_MakePoint(${lng}, ${lat})::geography) AS distance
        FROM locations l
        LEFT JOIN LATERAL (
          SELECT COUNT(*)::int AS total FROM posts p
          WHERE p.location_id = l.id
          AND p.uploaded_at > (NOW() AT TIME ZONE 'UTC') - INTERVAL '7 days'
        ) recent ON true
        WHERE ST_DWithin(l.coordinates, ST_MakePoint(${lng}, ${lat})::geography, ${MAX_RADIUS_METER})
        AND EXISTS (SELECT 1 FROM posts p WHERE p.location_id = l.id)
        ORDER BY recent.total DESC, l.post_count DESC, distance ASC, l.id
        LIMIT 20
      )
      SELECT ${geoService.placeColumns}, ranked.distance, ranked.recent_posts
      FROM ranked
      JOIN locations l ON l.id = ranked.id
      ${geoService.placeJoins}
      ORDER BY ranked.recent_posts DESC, l.post_count DESC, ranked.distance ASC, l.id;
    `;

    res.json(locations);
  } catch (error) {
    next(error);
  }
};

// GET /api/locations/search?q=
const searchLocations = async (req, res, next) => {
  try {
    // ?q=a&q=b menjadi array.
    if (!isText(req.query.q, 100)) return res.json([]);
    const q = req.query.q.trim();
    if (q.length < 2) return res.json([]);

    // strpos, bukan LIKE: % dan _ dari pengguna bukan wildcard.
    const locations = await prisma.$queryRaw`
      WITH found AS (
        SELECT id FROM locations
        WHERE strpos(lower(name), lower(${q})) > 0
        ORDER BY post_count DESC, id
        LIMIT 5
      )
      SELECT ${geoService.placeColumns}
      FROM found
      JOIN locations l ON l.id = found.id
      ${geoService.placeJoins}
      ORDER BY l.post_count DESC, l.id;
    `;

    res.json(locations);
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getNearbyLocations,
  getLocationDetail,
  getTrendingLocations,
  searchLocations
};
