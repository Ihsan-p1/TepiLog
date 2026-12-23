const request = require('supertest');
const app = require('../src/app');
const prisma = require('../src/config/db');

// Same guard as auth.test.js: the DB suite runs only against TEST_DATABASE_URL.
const HAS_TEST_DB = Boolean(process.env.TEST_DATABASE_URL);
const describeDb = HAS_TEST_DB ? describe : describe.skip;

describeDb('GET /api/locations (integration)', () => {
  beforeEach(async () => {
    await prisma.location.deleteMany();
    await prisma.user.deleteMany();
  });

  afterAll(async () => {
    await prisma.location.deleteMany();
    await prisma.user.deleteMany();
    await prisma.$disconnect();
  });

  it('returns the newest photo as cover and the capture date span', async () => {
    const user = await prisma.user.create({
      data: { email: 'peta@test.local', username: 'peta', password: 'x' },
    });
    const location = await prisma.location.create({
      data: { name: 'Gunung Prau', latitude: -7.1867, longitude: 109.9228, post_count: 2 },
    });
    const post = (url, takenAt) => ({
      user_id: user.id,
      location_id: location.id,
      media_url: url,
      media_type: 'photo',
      taken_at: new Date(takenAt),
    });
    await prisma.post.createMany({
      data: [
        post('https://img/old.jpg', '2019-08-17T22:00:00Z'),
        post('https://img/new.jpg', '2025-05-27T22:15:00Z'),
      ],
    });

    const res = await request(app)
      .get('/api/locations')
      .query({ lat: -7.1867, lng: 109.9228 });

    expect(res.status).toBe(200);
    expect(res.body).toHaveLength(1);
    expect(res.body[0].cover_url).toBe('https://img/new.jpg');
    expect(new Date(res.body[0].first_taken_at).toISOString()).toBe('2019-08-17T22:00:00.000Z');
    expect(new Date(res.body[0].last_taken_at).toISOString()).toBe('2025-05-27T22:15:00.000Z');
  });

  it('ignores photos without a capture date for the cover and the span', async () => {
    const user = await prisma.user.create({
      data: { email: 'peta@test.local', username: 'peta', password: 'x' },
    });
    const place = (name) =>
      prisma.location.create({ data: { name, latitude: -7.1867, longitude: 109.9228 } });
    const mixed = await place('Campuran');
    const undated = await place('Tanpa tanggal');
    const post = (location, url, takenAt, id) => ({
      ...(id && { id }),
      user_id: user.id,
      location_id: location.id,
      media_url: url,
      media_type: 'photo',
      taken_at: takenAt,
    });
    await prisma.post.createMany({
      data: [
        post(mixed, 'https://img/dated.jpg', new Date('2019-08-17T22:00:00Z')),
        post(mixed, 'https://img/undated.jpg', null),
        // Same tie-break as the feed: the higher id comes first.
        post(undated, 'https://img/second.jpg', null, '00000000-0000-4000-8000-000000000001'),
        post(undated, 'https://img/first.jpg', null, 'f0000000-0000-4000-8000-000000000001'),
      ],
    });

    const res = await request(app)
      .get('/api/locations')
      .query({ lat: -7.1867, lng: 109.9228 });

    expect(res.status).toBe(200);
    const byId = Object.fromEntries(res.body.map((l) => [l.id, l]));
    expect(byId[mixed.id].cover_url).toBe('https://img/dated.jpg');
    expect(byId[mixed.id].first_taken_at).toBe('2019-08-17T22:00:00.000Z');
    expect(byId[mixed.id].last_taken_at).toBe('2019-08-17T22:00:00.000Z');
    expect(byId[undated.id].cover_url).toBe('https://img/first.jpg');
    expect(byId[undated.id].first_taken_at).toBeNull();
    expect(byId[undated.id].last_taken_at).toBeNull();
  });

  it('returns null cover for a place with no photos', async () => {
    await prisma.location.create({
      data: { name: 'Kosong', latitude: -7.1867, longitude: 109.9228 },
    });

    const res = await request(app)
      .get('/api/locations')
      .query({ lat: -7.1867, lng: 109.9228 });

    expect(res.status).toBe(200);
    expect(res.body[0].cover_url).toBeNull();
    expect(res.body[0].first_taken_at).toBeNull();
  });
});
