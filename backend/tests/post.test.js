jest.mock('../src/services/cloudinary.service', () => ({
  uploadToCloudinary: jest.fn().mockResolvedValue({ url: 'https://img/baru.jpg', public_id: 'baru' }),
  deleteFromCloudinary: jest.fn(),
}));

const request = require('supertest');
const jwt = require('jsonwebtoken');
const app = require('../src/app');
const prisma = require('../src/config/db');

// Same guard as auth.test.js: the DB suite runs only against TEST_DATABASE_URL.
const HAS_TEST_DB = Boolean(process.env.TEST_DATABASE_URL);
const describeDb = HAS_TEST_DB ? describe : describe.skip;

describeDb('Posts without a capture date (integration)', () => {
  let user;
  let bearer;

  beforeEach(async () => {
    await prisma.location.deleteMany();
    await prisma.user.deleteMany();
    user = await prisma.user.create({
      data: { email: 'foto@test.local', username: 'foto', password: 'x' },
    });
    bearer = `Bearer ${jwt.sign({ id: user.id, email: user.email }, process.env.JWT_SECRET)}`;
  });

  afterAll(async () => {
    await prisma.location.deleteMany();
    await prisma.user.deleteMany();
    await prisma.$disconnect();
  });

  const upload = (fields) => {
    const req = request(app)
      .post('/api/posts')
      .set('Authorization', bearer)
      .field('latitude', '-7.1867')
      .field('longitude', '109.9228');
    for (const [key, value] of Object.entries(fields)) req.field(key, value);
    return req.attach('photo', Buffer.from('x'), { filename: 'a.jpg', contentType: 'image/jpeg' });
  };

  it('stores no capture date when the client sends none', async () => {
    const res = await upload({});

    expect(res.status).toBe(201);
    expect(res.body.taken_at).toBeNull();
    expect(res.body.uploaded_at).toEqual(expect.any(String));
  });

  it('keeps the capture date the client sends', async () => {
    const res = await upload({ taken_at: '2019-08-17T22:00:00.000Z' });

    expect(res.status).toBe(201);
    expect(res.body.taken_at).toBe('2019-08-17T22:00:00.000Z');
  });

  // Page sizes put the page edge before, on and after the dated/undated border.
  it.each([1, 2, 3, 4, 5])('pages through dated then undated photos, %i at a time', async (limit) => {
    const location = await prisma.location.create({
      data: { name: 'Gunung Prau', latitude: -7.1867, longitude: 109.9228 },
    });
    const post = (name, takenAt) => ({
      user_id: user.id,
      location_id: location.id,
      media_url: name,
      media_type: 'photo',
      taken_at: takenAt && new Date(takenAt),
    });
    await prisma.post.createMany({
      data: [
        post('u1', null),
        post('2019', '2019-08-17T22:00:00Z'),
        post('u2', null),
        post('2025', '2025-05-27T22:15:00Z'),
        post('u3', null),
        post('2021', '2021-01-01T00:00:00Z'),
      ],
    });

    const seen = [];
    let cursor;
    for (let page = 0; page < 10; page++) {
      const res = await request(app)
        .get('/api/posts')
        .set('Authorization', bearer)
        .query({ location_id: location.id, limit, ...(cursor && { cursor }) });
      expect(res.status).toBe(200);
      expect(res.body.data.length).toBeLessThanOrEqual(limit);
      seen.push(...res.body.data.map((p) => p.media_url));
      cursor = res.body.nextCursor;
      if (!res.body.hasMore) break;
    }

    expect(seen.slice(0, 3)).toEqual(['2025', '2021', '2019']);
    expect(seen.slice(3).sort()).toEqual(['u1', 'u2', 'u3']);
  });

  it('pages through photos that share one capture date', async () => {
    const location = await prisma.location.create({
      data: { name: 'Gunung Prau', latitude: -7.1867, longitude: 109.9228 },
    });
    await prisma.post.createMany({
      data: ['a', 'b', 'c'].map((name) => ({
        user_id: user.id,
        location_id: location.id,
        media_url: name,
        media_type: 'photo',
        taken_at: new Date('2025-05-27T22:15:00Z'),
      })),
    });
    const page = (cursor) =>
      request(app)
        .get('/api/posts')
        .set('Authorization', bearer)
        .query({ location_id: location.id, limit: 2, ...(cursor && { cursor }) });

    const first = await page();
    const second = await page(first.body.nextCursor);

    const seen = [...first.body.data, ...second.body.data].map((p) => p.media_url);
    expect(seen.sort()).toEqual(['a', 'b', 'c']);
    expect(second.body.hasMore).toBe(false);
  });

  it('gives an empty page for a cursor that is gone or from another place', async () => {
    const place = (name) =>
      prisma.location.create({ data: { name, latitude: -7.1867, longitude: 109.9228 } });
    const post = (location, takenAt) =>
      prisma.post.create({
        data: {
          user_id: user.id,
          location_id: location.id,
          media_url: 'x',
          media_type: 'photo',
          taken_at: new Date(takenAt),
        },
      });
    const [here, elsewhere] = [await place('Prau'), await place('Lain')];
    await post(here, '2019-08-17T22:00:00Z');
    const foreign = await post(elsewhere, '2025-05-27T22:15:00Z');

    // A user id is a valid UUID that is no post.
    for (const cursor of [user.id, foreign.id]) {
      const res = await request(app)
        .get('/api/posts')
        .set('Authorization', bearer)
        .query({ location_id: here.id, cursor });

      expect(res.status).toBe(200);
      expect(res.body).toEqual({ data: [], nextCursor: null, hasMore: false });
    }
  });
});
