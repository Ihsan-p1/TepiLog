const request = require('supertest');
const jwt = require('jsonwebtoken');
const app = require('../src/app');
const prisma = require('../src/config/db');

// Same guard as auth.test.js: the DB suite runs only against TEST_DATABASE_URL.
const HAS_TEST_DB = Boolean(process.env.TEST_DATABASE_URL);
const describeDb = HAS_TEST_DB ? describe : describe.skip;

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;
const PRAU = { lat: -7.1867, lng: 109.9228 };

describeDb('Ranked and saved places (integration)', () => {
  let user;

  beforeEach(async () => {
    await prisma.location.deleteMany();
    await prisma.user.deleteMany();
    user = await prisma.user.create({
      data: { email: 'ramai@test.local', username: 'ramai', password: 'x' },
    });
  });

  afterAll(async () => {
    await prisma.location.deleteMany();
    await prisma.user.deleteMany();
    await prisma.$disconnect();
  });

  /** A place with one photo per entry of [ages], each uploaded that long ago. */
  const place = async (name, ages, { latitude = PRAU.lat, longitude = PRAU.lng } = {}) => {
    const location = await prisma.location.create({
      data: { name, latitude, longitude, post_count: ages.length },
    });
    await prisma.post.createMany({
      data: ages.map((age, i) => ({
        user_id: user.id,
        location_id: location.id,
        media_url: `https://img/${name}-${i}.jpg`,
        media_type: 'photo',
        taken_at: new Date(Date.UTC(2020 + i, 0, 1)),
        uploaded_at: new Date(Date.now() - age),
      })),
    });
    return location;
  };

  const trending = (query = PRAU) => request(app).get('/api/locations/trending').query(query);

  describe('GET /api/locations/trending', () => {
    it('ranks places by photos uploaded in the last 7 days, with cover and distance', async () => {
      await place('satu', [HOUR]);
      await place('dua', [HOUR, 2 * DAY, 30 * DAY], { latitude: PRAU.lat + 0.1 });

      const res = await trending();

      expect(res.status).toBe(200);
      expect(res.body.map((l) => [l.name, l.recent_posts])).toEqual([['dua', 2], ['satu', 1]]);
      expect(res.body[0].cover_url).toBe('https://img/dua-2.jpg');
      expect(res.body[0].post_count).toBe(3);
      expect(res.body[0].distance).toBeGreaterThan(10000);
      expect(res.body[0].distance).toBeLessThan(12000);
      expect(res.body[0].first_taken_at).toBe('2020-01-01T00:00:00.000Z');
    });

    it('counts the full 7 days whatever the time zone of the database session', async () => {
      await place('tepi', [7 * DAY - HOUR, 7 * DAY + HOUR]);

      const res = await trending();

      expect(res.body[0].recent_posts).toBe(1);
    });

    it('lists places without new photos after them, most photos first', async () => {
      await place('lama-satu', [30 * DAY]);
      await place('lama-tiga', [30 * DAY, 31 * DAY, 32 * DAY]);
      await place('baru', [HOUR]);

      const res = await trending();

      expect(res.body.map((l) => [l.name, l.recent_posts])).toEqual([
        ['baru', 1],
        ['lama-tiga', 0],
        ['lama-satu', 0],
      ]);
    });

    it('leaves out places without photos and places beyond 50 km', async () => {
      await place('kosong', []);
      await place('jauh', [HOUR], { latitude: PRAU.lat + 1 });

      const res = await trending();

      expect(res.body).toEqual([]);
    });

    it.each([
      [{}],
      [{ lat: 'abc', lng: '109' }],
      [{ lat: '12abc', lng: '109' }],
      [{ lat: '95', lng: '109' }],
      [{ lat: '-7', lng: '200' }],
    ])('answers 400 for coordinates %j', async (query) => {
      const res = await trending(query);
      expect(res.status).toBe(400);
      expect((await request(app).get('/api/locations').query(query)).status).toBe(400);
    });

    it('stops at 20 places and counts a photo stored with the default upload time', async () => {
      for (let i = 0; i < 21; i += 1) await place(`p${i}`, [30 * DAY]);
      const fresh = await place('segar', []);
      await prisma.post.create({
        data: { user_id: user.id, location_id: fresh.id, media_url: 'https://img/x.jpg', media_type: 'photo' },
      });

      const res = await trending();

      expect(res.body).toHaveLength(20);
      expect(res.body[0]).toMatchObject({ name: 'segar', recent_posts: 1 });
    });
  });

  describe('GET /api/locations/search', () => {
    const search = (q) => request(app).get('/api/locations/search').query({ q });

    it('finds places by part of the name, most photos first, with cover and years', async () => {
      await place('Bukit Prau', [HOUR]);
      await place('Gunung Prau', [HOUR, HOUR]);
      await place('Telaga Warna', [HOUR]);

      const res = await search('prau');

      expect(res.status).toBe(200);
      expect(res.body.map((l) => l.name)).toEqual(['Gunung Prau', 'Bukit Prau']);
      expect(res.body[0].cover_url).toBe('https://img/Gunung Prau-1.jpg');
      expect(res.body[0].last_taken_at).toBe('2021-01-01T00:00:00.000Z');
    });

    it('reads % and _ as themselves', async () => {
      await place('Prau', [HOUR]);
      expect((await search('%%')).body).toEqual([]);
      expect((await search('P__u')).body).toEqual([]);
    });
  });

  describe('GET /api/saved', () => {
    it('returns saved places newest save first, with cover and capture span', async () => {
      const first = await place('pertama', [HOUR, HOUR]);
      const second = await place('kedua', []);
      await prisma.savedLocation.createMany({
        data: [
          { user_id: user.id, location_id: first.id, saved_at: new Date(Date.now() - DAY) },
          { user_id: user.id, location_id: second.id },
        ],
      });
      const other = await prisma.user.create({
        data: { email: 'lain@test.local', username: 'lain', password: 'x' },
      });
      await prisma.savedLocation.create({ data: { user_id: other.id, location_id: first.id } });
      const token = jwt.sign({ id: user.id, email: user.email }, process.env.JWT_SECRET);

      const res = await request(app).get('/api/saved').set('Authorization', `Bearer ${token}`);

      expect(res.status).toBe(200);
      expect(res.body.map((l) => l.name)).toEqual(['kedua', 'pertama']);
      expect(res.body[0].cover_url).toBeNull();
      expect(res.body[1].cover_url).toBe('https://img/pertama-1.jpg');
      expect(res.body[1].last_taken_at).toBe('2021-01-01T00:00:00.000Z');
      expect(res.body[1].saved_at).toBeDefined();
    });
  });
});
