import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tepilog/app/main_shell.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/auth/presentation/screens/welcome_screen.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/map/presentation/screens/home_screen.dart';
import 'package:tepilog/features/map/presentation/widgets/place_card.dart';
import 'package:tepilog/features/map/presentation/widgets/year_chapters.dart';
import 'package:tepilog/features/post/data/lost_photo.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/features/post/presentation/screens/post_detail_screen.dart';
import 'package:tepilog/features/post/presentation/widgets/photo_pager.dart';
import 'package:tepilog/features/trending/presentation/screens/trending_screen.dart';
import 'package:tepilog/l10n/app_localizations_en.dart';
import 'package:tepilog/l10n/app_localizations_id.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';

class _Demo extends DemoModeNotifier {
  _Demo(this.on);
  final bool on;
  @override
  bool build() => on;
}

class _Unauthed extends AuthNotifier {
  @override
  AuthState build() => AuthState(status: AuthStatus.unauthenticated);
}

Widget _app(Locale locale, Widget home) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('id')],
      theme: AppTheme.light,
      home: home,
    );

void main() {
  final en = AppLocalizationsEn();
  final id = AppLocalizationsId();

  group('formatting helpers in English and Indonesian', () {
    test('fotoSpan and mapCountLine pluralize properly in English', () {
      expect(fotoSpan(1, 2025, 2025, en), '1 photo · 2025');
      expect(fotoSpan(20, 2019, 2025, en), '20 photos · 2019–2025');
      expect(fotoSpan(1, 2025, 2025, id), '1 foto · 2025');

      final oneLoc = Location(id: '1', name: 'Gunung Prau', latitude: 0, longitude: 0, postCount: 1);
      expect(
        mapCountLine(MapState(cameraPosition: const LatLng(0, 0), locations: [oneLoc]), en),
        '1 place in this area',
      );
      expect(
        mapCountLine(MapState(cameraPosition: const LatLng(0, 0), locations: [oneLoc, oneLoc]), en),
        '2 places in this area',
      );
      expect(
        mapCountLine(MapState(cameraPosition: const LatLng(0, 0), error: 'Gagal memuat peta'), en),
        "Couldn't load map",
      );
    });

    test('captureLine, formatDay, and YearChapter use locale months and clock format', () {
      final dt = DateTime(2025, 5, 28, 8, 34);
      expect(formatDay(dt, en), '28 May 2025');
      expect(formatDay(dt, id), '28 Mei 2025');
      expect(captureLine(dt, en), startsWith('Taken 28 May 2025 at 08:34'));
      expect(captureLine(dt, id), startsWith('Diambil 28 Mei 2025 pukul 08.34'));
      expect(captureLine(null, en), 'Date unknown');

      final post = PostModel(
        id: 'p1',
        userId: 'u1',
        locationId: 'l1',
        mediaUrl: 'asset:assets/demo/prau/prau-01.jpg',
        mediaType: 'photo',
        takenAt: dt,
        uploadedAt: dt,
      );
      final chapter = YearChapter(2025, [post]);
      expect(chapter.lineFor(en), 'May · 1 photo');
      expect(chapter.lineFor(id), 'Mei · 1 foto');
      expect(YearChapter(null, [post]).titleFor(en), 'Undated');
    });

    test('recentLine and localizeError translate cleanly to English', () {
      final loc = Location(
        id: '1',
        name: 'Prau',
        latitude: 0,
        longitude: 0,
        postCount: 2,
        recentPosts: 1,
        distance: 400,
      );
      expect(recentLine(loc, en), '1 new photo · under 1\u00A0km');
      expect(recentLine(loc, id), '1 foto baru · kurang dari 1\u00A0km');
      expect(localizeError('Email atau kata sandi salah.', en), 'Incorrect email or password.');
      expect(localizeError('Email sudah digunakan.', en), 'This email is already in use.');
      expect(localizeError('Nama pengguna sudah digunakan.', en), 'This username is already taken.');
      expect(
        localizeError('Terlalu banyak percobaan, coba lagi dalam beberapa menit.', en),
        'Too many attempts. Try again in a few minutes.',
      );
      expect(localizeError('Ukuran foto maksimal 10 MB.', en), 'Photos can be at most 10 MB.');
      expect(
        localizeError('Pesan server baru yang belum dikenal.', en),
        "Request couldn't be completed. Try again.",
      );
      expect(
        localizeError('Pesan server baru yang belum dikenal.', id),
        'Pesan server baru yang belum dikenal.',
      );
      expect(localizePlaceName('seed-loc-prau', 'Gunung Prau', en), 'Mount Prau');
      expect(localizePlaceName('seed-loc-prau', 'Gunung Prau', id), 'Gunung Prau');
      expect(localizePlaceName('custom-1', 'Gunung Prau', en), 'Gunung Prau');
      expect(localizePlaceName('custom-1', null, en), 'Unnamed place');
    });
  });

  testWidgets('WelcomeScreen renders English copy under Locale(en)', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith(_Unauthed.new)],
        child: _app(const Locale('en'), const WelcomeScreen()),
      ),
    );

    expect(find.text('Every place tells its own story across time.'), findsOneWidget);
    expect(find.text('Try without an account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Setiap tempat punya ceritanya sendiri dari waktu ke waktu.'), findsNothing);
  });

  testWidgets('MainShell and HomeScreen render English tabs, banner, and title', (tester) async {
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) =>
              handler.resolve(Response(requestOptions: options, data: const [], statusCode: 200)),
        ),
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          demoModeProvider.overrideWith(() => _Demo(true)),
          lostPhotoProvider.overrideWithValue(() async => null),
          dioProvider.overrideWithValue(dio),
        ],
        child: _app(
          const Locale('en'),
          MainShell(currentIndex: 0, onTabChanged: (_) {}, child: const HomeScreen()),
        ),
      ),
    );

    expect(find.text('Map'), findsNWidgets(2));
    expect(find.text('Demo mode · local data · photos © Tomorrow'), findsOneWidget);
    expect(find.text('No photos in this area yet'), findsOneWidget);
    expect(find.text('Peta'), findsNothing);
  });

  testWidgets('PostDetailScreen renders English capture and upload dates under Locale(en)', (
    tester,
  ) async {
    final postJson = {
      'id': 'p1',
      'user_id': 'u1',
      'location_id': 'seed-loc-prau',
      'media_url': 'asset:assets/demo/prau/prau-01.jpg',
      'media_type': 'photo',
      'caption': null,
      'taken_at': '2025-05-28T01:34:00.000Z',
      'uploaded_at': '2025-06-01T00:00:00.000Z',
      'user': {'id': 'u1', 'username': 'tomorrow'},
      'location': {
        'id': 'seed-loc-prau',
        'name': 'Gunung Prau',
        'latitude': -7.1867,
        'longitude': 109.9228,
      },
    };
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path.contains('/comments/')) {
              return handler.resolve(Response(requestOptions: options, data: const [], statusCode: 200));
            }
            if (options.path.endsWith('/posts')) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  data: {'data': [postJson], 'nextCursor': null, 'hasMore': false},
                  statusCode: 200,
                ),
              );
            }
            return handler.resolve(Response(requestOptions: options, data: postJson, statusCode: 200));
          },
        ),
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(dio),
          photoSchemeProvider.overrideWith((ref, key) async => null),
        ],
        child: _app(const Locale('en'), const PostDetailScreen(postId: 'p1')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.textContaining('Taken 28 May 2025 at'), findsOneWidget);
    expect(find.textContaining('uploaded 1 Jun 2025'), findsOneWidget);
    expect(find.text('Mount Prau'), findsOneWidget);
    expect(find.text('No comments yet. Write the first one below.'), findsOneWidget);
    expect(find.text('Write a comment…'), findsOneWidget);
  });

  testWidgets('MainShell tab bar fits at 320 dp and 360 dp with 2x text in English', (
    tester,
  ) async {
    for (final width in [320.0, 360.0]) {
      for (final tab in [0, 1, 2, 3]) {
        tester.view.physicalSize = Size(width * 2, 1280);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              demoModeProvider.overrideWith(() => _Demo(false)),
              lostPhotoProvider.overrideWithValue(() async => null),
            ],
            child: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 640),
                textScaler: const TextScaler.linear(2.0),
              ),
              child: _app(
                const Locale('en'),
                MainShell(currentIndex: tab, onTabChanged: (_) {}, child: const SizedBox.expand()),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: 'overflow at width=$width tab=$tab');
      }
    }

    // Normal phone width at 1.0x must never ellipsize any tab label.
    tester.view.physicalSize = const Size(822, 1600);
    tester.view.devicePixelRatio = 2;
    for (final (tab, label) in [(0, 'Map'), (1, 'Trending'), (2, 'Upload'), (3, 'Me')]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            demoModeProvider.overrideWith(() => _Demo(false)),
            lostPhotoProvider.overrideWithValue(() async => null),
          ],
          child: _app(
            const Locale('en'),
            MainShell(currentIndex: tab, onTabChanged: (_) {}, child: const SizedBox.expand()),
          ),
        ),
      );
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.didExceedMaxLines, isFalse, reason: '$label was truncated');
    }
  });
}
