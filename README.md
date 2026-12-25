# TepiLog

[![CI](https://github.com/Ihsan-p1/TepiLog/actions/workflows/ci.yml/badge.svg)](https://github.com/Ihsan-p1/TepiLog/actions/workflows/ci.yml)

TepiLog is a photo archive built around places instead of people. Each place has its own timeline, ordered by when the
photos were taken.

It started from a personal frustration. As a photographer, I'd often research a location before heading out, scrolling
through Google Maps reviews and Instagram geotags. But the photos were always the best-case version of a place: perfect
lighting, ideal conditions, carefully edited. I'd arrive and find something completely different. There was no way to know
what the place had looked like recently.

A photo taken two years ago tells a different story than one taken last week. In TepiLog, you can tell which one you're
looking at.

<img src="img/screens.png" width="760" alt="Three screens of the app. First, the map around Dieng Kulon with a photo pin and card for Mount Prau (20 photos from 2025). Second, Mount Prau's page showing its 20 photos from May 2025 in a grid. Third, a single photo labelled as taken on 28 May 2025 at 08:34 and uploaded on 1 June 2025.">

*The map, a place timeline, and a photo showing its capture date separate from its upload date. The app follows your phone's language (English and Indonesian).*

## Every photo keeps its real date

```mermaid
flowchart LR
    P[Pick a photo] --> D{Does the file have<br/>a capture date?}
    D -->|yes| T[Show that date]
    D -->|no| U[Show it as unknown]
    T --> S[Remove GPS and<br/>camera serial number]
    U --> S
    S --> L{Is there a place<br/>within 50 m?}
    L -->|yes| J[Add it to that place]
    L -->|no| N[Create a new place]
```

The app reads the capture date from the photo's EXIF data. If there isn't one, the photo is marked as undated and goes to
the end of the timeline. The upload date is never used as a substitute.

You choose where the photo was taken. If that spot is within 50 metres of a place that already exists, the photo joins it.
Without this, one viewpoint could end up as ten pins on the map.

Anyone can download the photos, so the app removes the GPS coordinates and the camera's serial number before a photo leaves
your phone. If the connection drops during an upload, you can try again without creating a duplicate.

You can also save places, comment on photos, and see which places nearby got the most new photos this week.

TepiLog isn't online yet, and there's no APK to download. So far I've only run it on an Android emulator. CI runs 77 server
tests with a real PostGIS database and 229 app tests.

## Run it

The app is written in Flutter with Riverpod. The server uses Node, Express, Prisma and PostgreSQL with PostGIS, and photos
are stored on Cloudinary.

**You can try the demo without a server.** You need Flutter 3.41 or newer and a Google Maps key (Maps SDK for Android).
Create a file named `.env` in the project root with `MAPS_API_KEY=your_key`, start an Android emulator, then run:

```bash
cd mobile
flutter pub get
flutter run
```

The app will try to connect to the server. Tap "Try without an account first" (or "Coba tanpa akun dulu" in Indonesian) to open the demo.
`flutter test` runs the app tests, with no emulator needed.

To create accounts and upload photos to a real server, follow [backend/README.md](backend/README.md). The API and the server
tests are described there too.

## Licence

The code is [MIT](LICENSE). The demo photos in `mobile/assets/demo/prau/`, which also appear in the screenshots, are not:
they are © Tomorrow, all rights reserved ([terms](mobile/assets/demo/LICENSE)).
