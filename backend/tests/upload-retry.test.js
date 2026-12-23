jest.mock('../src/services/cloudinary.service', () => ({
  uploadToCloudinary: jest.fn(),
  deleteFromCloudinary: jest.fn().mockResolvedValue({}),
}));

const crypto = require('crypto');
const http = require('http');
const request = require('supertest');
const jwt = require('jsonwebtoken');
const app = require('../src/app');
const prisma = require('../src/config/db');
const { uploadToCloudinary, deleteFromCloudinary } = require('../src/services/cloudinary.service');

const describeDb = process.env.TEST_DATABASE_URL ? describe : describe.skip;

describeDb('Sending the same photo again (integration)', () => {
  let bearer;
  let otherBearer;

  const signUp = async (name) => {
    const user = await prisma.user.create({
      data: { email: `${name}@test.local`, username: name, password: 'x' },
    });
    return `Bearer ${jwt.sign({ id: user.id, email: user.email }, process.env.JWT_SECRET)}`;
  };

  beforeEach(async () => {
    await prisma.location.deleteMany();
    await prisma.user.deleteMany();
    bearer = await signUp('satu');
    otherBearer = await signUp('dua');
    let n = 0;
    uploadToCloudinary.mockReset().mockImplementation(async () => {
      n += 1;
      return { url: `https://img/${n}.jpg`, public_id: `file${n}` };
    });
    deleteFromCloudinary.mockClear();
  });

  afterEach(() => jest.restoreAllMocks());

  afterAll(async () => {
    await prisma.location.deleteMany();
    await prisma.user.deleteMany();
    await prisma.$disconnect();
  });

  const upload = (id, as = bearer) => {
    const req = request(app)
      .post('/api/posts')
      .set('Authorization', as)
      .field('latitude', '-7.1867')
      .field('longitude', '109.9228');
    if (id) req.field('id', id);
    return req.attach('photo', Buffer.from('x'), { filename: 'a.jpg', contentType: 'image/jpeg' });
  };

  const stored = async () => {
    const place = await prisma.location.findFirst();
    return { posts: await prisma.post.count(), counted: place?.post_count ?? 0 };
  };

  it('answers with the stored photo and stores nothing twice', async () => {
    const id = crypto.randomUUID();
    const first = await upload(id);
    const again = await upload(id);

    expect([first.status, again.status]).toEqual([201, 200]);
    expect(first.body.id).toBe(id);
    expect(again.body).toEqual(first.body);
    expect(uploadToCloudinary).toHaveBeenCalledTimes(1);
    expect(await stored()).toEqual({ posts: 1, counted: 1 });
  });

  it('keeps one of two that arrive together and removes the other file', async () => {
    const id = crypto.randomUUID();
    const both = await Promise.all([upload(id), upload(id)]);

    expect(both.map((r) => r.body.id)).toEqual([id, id]);
    expect(await stored()).toEqual({ posts: 1, counted: 1 });
    expect(deleteFromCloudinary).toHaveBeenCalledTimes(uploadToCloudinary.mock.calls.length - 1);
  });

  it("does not hand out another user's photo", async () => {
    const id = crypto.randomUUID();
    await upload(id);
    const res = await upload(id, otherBearer);

    expect(res.status).toBe(409);
    expect(res.body.media_url).toBeUndefined();
    expect(uploadToCloudinary).toHaveBeenCalledTimes(1);
  });

  it('refuses an id that is no UUID', async () => {
    const res = await upload('bukan-uuid');
    expect(res.status).toBe(400);
    expect(uploadToCloudinary).not.toHaveBeenCalled();
  });

  it('removes the file when the photo cannot be saved', async () => {
    jest.spyOn(prisma, '$transaction').mockRejectedValue(new Error('database gone'));
    const res = await upload();

    expect(res.status).toBe(500);
    expect(deleteFromCloudinary).toHaveBeenCalledWith('file1');
  });

  it('stores nothing once the sender has hung up', async () => {
    const server = app.listen(0);
    const removed = new Promise((resolve) => {
      deleteFromCloudinary.mockImplementationOnce(async (file) => resolve(file));
    });
    const boundary = 'x';
    const part = (head, value) =>
      `--${boundary}\r\nContent-Disposition: form-data; ${head}\r\n\r\n${value}\r\n`;
    const req = http.request({
      port: server.address().port,
      method: 'POST',
      path: '/api/posts',
      headers: {
        Authorization: bearer,
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
      },
    });
    req.on('error', () => {});
    uploadToCloudinary.mockImplementationOnce(async () => {
      req.destroy();
      await new Promise((resolve) => setTimeout(resolve, 200));
      return { url: 'https://img/late.jpg', public_id: 'late' };
    });
    req.end(
      part('name="latitude"', '-7.1867') +
        part('name="longitude"', '109.9228') +
        part('name="photo"; filename="a.jpg"\r\nContent-Type: image/jpeg', 'x') +
        `--${boundary}--\r\n`
    );

    expect(await removed).toBe('late');
    expect((await stored()).posts).toBe(0);
    await new Promise((resolve) => server.close(resolve));
  });
});
