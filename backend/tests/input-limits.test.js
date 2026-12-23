const request = require('supertest');
const jwt = require('jsonwebtoken');

jest.mock('../src/services/cloudinary.service', () => ({
  uploadToCloudinary: jest.fn(),
  deleteFromCloudinary: jest.fn(),
}));

const app = require('../src/app');
const prisma = require('../src/config/db');
const { uploadToCloudinary } = require('../src/services/cloudinary.service');

const describeDb = process.env.TEST_DATABASE_URL ? describe : describe.skip;
const ID = '00000000-0000-4000-8000-000000000001';

describeDb('Input limits (integration)', () => {
  const token = () => jwt.sign({ id: ID, email: 'a@test.local' }, process.env.JWT_SECRET);
  const as = (req) => req.set('Authorization', `Bearer ${token()}`);

  afterAll(() => prisma.$disconnect());

  it.each([
    [{ latitude: '999', longitude: '109' }],
    [{ latitude: '-7', longitude: '109', taken_at: 'bukan-tanggal' }],
    [{ latitude: '-7', longitude: '109', location_name: 'x'.repeat(256) }],
  ])('refuses an upload before the photo leaves the server %#', async (fields) => {
    const req = as(request(app).post('/api/posts'));
    Object.entries(fields).forEach(([k, v]) => req.field(k, v));
    const res = await req.attach('photo', Buffer.from('x'), {
      filename: 'a.jpg',
      contentType: 'image/jpeg',
    });

    expect(res.status).toBe(400);
    expect(uploadToCloudinary).not.toHaveBeenCalled();
  });

  it('names the limit when a photo is too large', async () => {
    const res = await as(request(app).post('/api/posts')).attach(
      'photo',
      Buffer.alloc(10 * 1024 * 1024 + 1),
      { filename: 'a.jpg', contentType: 'image/jpeg' }
    );
    expect(res.status).toBe(400);
    expect(res.body.error).toBe('Ukuran foto maksimal 10 MB');
  });

  it.each([
    ['caption', 'x'.repeat(1001)],
    ['caption', 'a\0b'],
    ['location_name', 'a\0b'],
  ])('refuses %s that is too long or holds a NUL %#', async (field, value) => {
    const res = await as(request(app).post('/api/posts'))
      .field('latitude', '-7')
      .field('longitude', '109')
      .field(field, value)
      .attach('photo', Buffer.from('x'), { filename: 'a.jpg', contentType: 'image/jpeg' });

    expect(res.status).toBe(400);
    expect(uploadToCloudinary).not.toHaveBeenCalled();
  });

  it.each(['a\0b', 'x'.repeat(101), '   '])('finds nothing for an odd search %#', async (q) => {
    const res = await request(app).get('/api/locations/search').query({ q });
    expect(res.status).toBe(200);
    expect(res.body).toEqual([]);
  });

  it.each(['-1', '0', 'abc'])('refuses radius %s', async (radius) => {
    const res = await request(app).get('/api/locations').query({ lat: 0, lng: 0, radius });
    expect(res.status).toBe(400);
  });

  it('keeps a huge radius within 50 km', async () => {
    const far = await prisma.location.create({ data: { name: 'jauh', latitude: 1, longitude: 0 } });
    const res = await request(app).get('/api/locations').query({ lat: 0, lng: 0, radius: 2e7 });
    await prisma.location.delete({ where: { id: far.id } });

    expect(res.status).toBe(200);
    expect(res.body.map((l) => l.name)).not.toContain('jauh');
  });

  it.each(['-5', 'abc', '1000000'])('answers a feed with limit %s', async (limit) => {
    const res = await as(request(app).get('/api/posts')).query({ location_id: ID, limit });
    expect(res.status).toBe(200);
  });

  it('says nothing about the database when an id is malformed or unknown', async () => {
    const malformed = await as(request(app).post('/api/saved/not-a-uuid'));
    const unknown = await as(request(app).post(`/api/saved/${ID}`));

    expect([malformed.status, unknown.status]).toEqual([400, 404]);
    for (const res of [malformed, unknown]) {
      expect(res.body.error).not.toMatch(/prisma|invocation|uuid/i);
    }
  });
});
