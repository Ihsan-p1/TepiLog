# TepiLog server

Node and Express API on PostgreSQL with PostGIS. The [main README](../README.md) explains what the app does.

## Setup

You need Node.js 20 or newer, PostgreSQL 14 or newer with PostGIS available, and a free Cloudinary account.

The settings live in `.env` in the project root. If you already made that file for the demo, add the lines from
`backend/.env.example` to it. Otherwise copy the example, from the project root:

```bash
cp -n backend/.env.example .env      # -n keeps an existing file
createdb tepilog
```

Fill in the database address, two JWT secrets and the Cloudinary keys. Add `MAPS_API_KEY=your_key`, without quotes, for the
map in the app.

The server reads that file, but the Prisma commands and the seed script do not, so give them the address in the shell:

```bash
cd backend
npm ci
export DATABASE_URL="postgresql://user:password@localhost:5432/tepilog"
npx prisma migrate deploy      # also turns on PostGIS
npx prisma generate
node prisma/seed.js            # 169 places in Indonesia
npm run dev                    # http://localhost:3000
```

In the Android emulator, the app looks for this server at `10.0.2.2:3000`. For a phone or another server, pass the address
when you build:

```bash
cd ../mobile
flutter run --dart-define=API_BASE_URL=https://your-server/api
```

`CORS_ORIGIN` is a comma-separated list of allowed web origins. Empty allows all of them, which is only for development.

## Tests

Tests use their own database, because they empty its tables. Without `TEST_DATABASE_URL`, the database tests are skipped.
Run these in `backend/`, after `npm ci` and `npx prisma generate`:

```bash
createdb tepilog_test
DATABASE_URL="postgresql://user:password@localhost:5432/tepilog_test" npx prisma migrate deploy
TEST_DATABASE_URL="postgresql://user:password@localhost:5432/tepilog_test" npm test
```

## API

All paths start with `/api`. A lock (🔒) means the request needs an access token.

| Method and path | What it does |
|---|---|
| `POST /auth/register`, `POST /auth/login` | Create an account, sign in |
| `POST /auth/refresh` | Swap a refresh token for a new pair |
| `POST /auth/logout` | End one session with `{ refreshToken }`, or all with `{ all: true }` (🔒 for all) |
| `GET /locations?lat=&lng=&radius=` | Places near a point |
| `GET /locations/trending?lat=&lng=` | Places within 50 km, most new photos in 7 days first |
| `GET /locations/search?q=` | Places by name |
| `GET /locations/:id` | One place |
| `GET /posts?location_id=&cursor=&limit=` 🔒 | A place's photos, one page at a time |
| `POST /posts` 🔒 | Upload a photo (multipart, field `photo`) |
| `GET /posts/:id`, `DELETE /posts/:id` 🔒 | One photo; delete your own |
| `GET /comments/:postId`, `POST /comments/:postId` 🔒 | Read and write comments |
| `DELETE /comments/:id` 🔒 | Delete your own comment |
| `GET /saved`, `POST /saved/:locationId`, `GET /saved/:locationId/check` 🔒 | Saved places |
| `GET /health` | Says whether the server is up |
| `GET /users/me`, `GET /users/me/posts` 🔒 | Your profile and photos |

## Why it works this way

**One pin per place.** An upload within 50 m of a known place joins it. A database lock makes two uploads at the same
moment wait for each other, so they cannot create the place twice. See `findOrCreateLocation` in
`src/services/geo.service.js`.

**Pages by cursor.** Photos are sorted by capture date, so a new upload can land in the middle of the list. Page numbers
would then skip or repeat photos. A cursor does not.

**Refresh tokens that can be revoked.** The database keeps a SHA-256 hash of each refresh token. Every use replaces the
token. If a replaced token is used again, the server treats it as stolen and ends all of that user's sessions.

**Sign-in protection.** Passwords are hashed with bcrypt (cost 12). Failed attempts are limited per IP address. An unknown
email still costs one bcrypt comparison, so response time does not show which emails exist.
