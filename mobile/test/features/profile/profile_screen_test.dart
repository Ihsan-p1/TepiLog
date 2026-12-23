import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/auth/domain/user.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/presentation/widgets/year_chapters.dart';
import 'package:tepilog/features/profile/presentation/providers/my_page_provider.dart';
import 'package:tepilog/features/profile/presentation/screens/profile_screen.dart';
import 'package:tepilog/features/profile/presentation/screens/saved_places_screen.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';

class _Demo extends DemoModeNotifier {
  _Demo(this.value);
  final bool value;
  @override
  bool build() => value;
}

class _SignedIn extends AuthNotifier {
  static int logouts = 0;
  @override
  AuthState build() => AuthState(
        status: AuthStatus.authenticated,
        user: User(
          id: 'u',
          email: 'tomorrow@contoh.id',
          username: 'tomorrow',
          createdAt: DateTime.utc(2025, 6, 10),
        ),
      );
  @override
  Future<void> logout() async => logouts++;

  void become(String? id) => state = id == null
      ? const AuthState(status: AuthStatus.unauthenticated)
      : AuthState(
          status: AuthStatus.authenticated,
          user: User(id: id, email: 'x@y.id', username: id, createdAt: DateTime.utc(2025)),
        );
}

int _seq = 0;
Map<String, dynamic> _post(String place, String? takenAt) => {
      'id': 'p${_seq++}',
      'media_url': 'asset:assets/demo/prau/prau-01.jpg',
      'media_type': 'photo',
      'taken_at': takenAt,
      'uploaded_at': '2026-01-01T00:00:00.000Z',
      'user_id': 'u',
      'location_id': place,
      'location': {'id': place, 'name': place, 'latitude': 0, 'longitude': 0},
    };

void main() {
  late List<Map<String, dynamic>> posts;
  late List<Map<String, dynamic>> saved;
  late bool fail;
  late int status;
  late int asked;

  setUp(() {
    posts = [];
    saved = [];
    fail = false;
    status = 200;
    asked = 0;
    _SignedIn.logouts = 0;
  });

  Future<void> pumpScreen(WidgetTester tester, {double textScale = 1, bool demo = false, Widget home = const ProfileScreen()}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
        asked++;
        if (status != 200) {
          final response = Response(requestOptions: o, statusCode: status);
          return h.reject(
              DioException.badResponse(statusCode: status, requestOptions: o, response: response));
        }
        fail
            ? h.reject(DioException(requestOptions: o, type: DioExceptionType.connectionError))
            : h.resolve(Response(
                requestOptions: o, data: o.path == '/saved' ? saved : posts, statusCode: 200));
      }));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        authProvider.overrideWith(_SignedIn.new),
        demoModeProvider.overrideWith(() => _Demo(demo)),
        photoSchemeProvider.overrideWith((ref, key) async => null),
      ],
      child: MaterialApp(theme: AppTheme.light, home: home),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
  }

  testWidgets('groups my photos by place, last uploaded place first', (tester) async {
    posts = [
      _post('Telaga Warna', null),
      _post('Gunung Prau', '2019-05-28T01:00:00.000Z'),
      _post('Telaga Warna', '2024-05-28T01:00:00.000Z'),
      _post('Gunung Prau', '2025-05-28T01:00:00.000Z'),
    ];
    await pumpScreen(tester);
    // Newest capture first, whatever the order of upload.
    expect(find.bySemanticsLabel('Foto 1 dari 2, Gunung Prau, 28 Mei 2025'), findsOneWidget);

    expect(find.text('tomorrow'), findsOneWidget);
    expect(find.text('4 foto di 2 tempat · bergabung Juni\u00A02025'), findsOneWidget);
    expect(find.text('2 foto · 2024'), findsOneWidget);
    expect(find.text('2 foto · 2019–2025'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Telaga Warna')).dy,
        lessThan(tester.getTopLeft(find.text('Gunung Prau')).dy));
    expect(find.textContaining('tempat disimpan'), findsNothing);
  });

  testWidgets('a place with many photos opens in place and closes again', (tester) async {
    posts = [for (var i = 1; i <= 8; i++) _post('Gunung Prau', '2025-05-0${i}T01:00:00.000Z')];
    await pumpScreen(tester);
    expect(find.byType(PhotoTile), findsNWidgets(3));

    await tester.tap(find.text('+5'));
    await tester.pump();
    expect(find.byType(PhotoTile), findsNWidgets(8));

    await tester.tap(find.text('Tampilkan lebih sedikit'));
    await tester.pump();
    expect(find.byType(PhotoTile), findsNWidgets(3));
  });

  testWidgets('a keyboard opens the rest at +N, not the photo under it', (tester) async {
    posts = [for (var i = 1; i <= 8; i++) _post('Gunung Prau', '2025-05-0${i}T01:00:00.000Z')];
    await pumpScreen(tester);
    // Settings, place, two photos, +5.
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('Tampilkan lebih sedikit'), findsOneWidget);
  });

  testWidgets('closing a long grid goes back to its place', (tester) async {
    posts = [
      _post('Telaga Warna', '2025-05-01T01:00:00.000Z'),
      for (var i = 0; i < 40; i++) _post('Gunung Prau', '2025-05-01T01:00:00.000Z'),
      for (var i = 0; i < 4; i++) _post('Tempat $i', '2025-05-01T01:00:00.000Z'),
    ];
    await pumpScreen(tester);
    await tester.tap(find.text('+37'));
    await tester.pump();
    await tester.ensureVisible(find.text('Tampilkan lebih sedikit'));
    await tester.pumpAndSettle();
    expect(find.text('Gunung Prau').hitTestable(), findsNothing);

    await tester.tap(find.text('Tampilkan lebih sedikit'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Gunung Prau')).dy, inInclusiveRange(0, 60));
  });

  testWidgets('an opened place that lost photos goes back to the block', (tester) async {
    posts = [for (var i = 1; i <= 5; i++) _post('Gunung Prau', '2025-05-0${i}T01:00:00.000Z')];
    await pumpScreen(tester);
    await tester.tap(find.text('+2'));
    await tester.pump();

    posts = posts.take(2).toList();
    ProviderScope.containerOf(tester.element(find.byType(ProfileScreen))).invalidate(myPageProvider);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(PhotoTile), findsNWidgets(2));
    expect(find.text('Tampilkan lebih sedikit'), findsNothing);
  });

  testWidgets('a server error is not blamed on the connection', (tester) async {
    status = 503;
    await pumpScreen(tester);
    expect(find.text('Fotomu gagal dimuat.'), findsOneWidget);
    expect(find.textContaining('Server sedang bermasalah'), findsOneWidget);
    expect(find.textContaining('koneksi'), findsNothing);
  });

  testWidgets('another user never sees the photos of the last one', (tester) async {
    posts = [_post('Rumah', '2025-05-28T01:00:00.000Z')];
    await pumpScreen(tester);
    expect(find.text('Rumah'), findsOneWidget);

    fail = true;
    (ProviderScope.containerOf(tester.element(find.byType(ProfileScreen)))
            .read(authProvider.notifier) as _SignedIn)
        .become('other');
    await tester.pump();
    expect(find.text('Rumah'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Rumah'), findsNothing);
    expect(find.text('Fotomu gagal dimuat.'), findsOneWidget);
  });

  testWidgets('signing out asks the server for nothing more', (tester) async {
    await pumpScreen(tester);
    final before = asked;
    (ProviderScope.containerOf(tester.element(find.byType(ProfileScreen)))
            .read(authProvider.notifier) as _SignedIn)
        .become(null);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(asked, before);
  });

  group('Disimpan', () {
    Map<String, dynamic> place(String name) => {
          'id': name,
          'name': name,
          'latitude': 0,
          'longitude': 0,
          'post_count': 3,
          'first_taken_at': '2023-01-02T00:00:00.000Z',
          'last_taken_at': '2024-01-02T00:00:00.000Z',
        };

    testWidgets('lists the saved places, also in large text', (tester) async {
      saved = [place('Candi Arjuna'), place('Taman Nasional Bromo Tengger Semeru')];
      await pumpScreen(tester, textScale: 2, home: const SavedPlacesScreen());

      expect(tester.takeException(), isNull);
      expect(find.text('2 tempat'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Buka Candi Arjuna, 3 foto · 2023–2024')),
        isSemantics(hasTapAction: true),
      );
      expect(find.byTooltip('Kembali'), findsOneWidget);
    });

    testWidgets('tells how to save when nothing is saved', (tester) async {
      await pumpScreen(tester, home: const SavedPlacesScreen());
      expect(find.text('Belum ada tempat yang disimpan'), findsOneWidget);
      expect(find.textContaining('ketuk tombol simpan'), findsOneWidget);
    });

    testWidgets('a failed load can be tried again', (tester) async {
      fail = true;
      await pumpScreen(tester, home: const SavedPlacesScreen());
      expect(find.text('Daftar ini gagal dimuat.'), findsOneWidget);
      expect(find.textContaining('Belum ada tempat'), findsNothing);

      fail = false;
      saved = [place('Candi Arjuna')];
      await tester.tap(find.text('Coba lagi'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Candi Arjuna'), findsOneWidget);
    });
  });

  testWidgets('a failed pull to refresh keeps the photos and says so', (tester) async {
    posts = [_post('Gunung Prau', '2025-05-28T01:00:00.000Z')];
    await pumpScreen(tester);

    fail = true;
    await tester.fling(find.text('Gunung Prau'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('Gunung Prau'), findsOneWidget);
    expect(find.text('Gagal memuat ulang.'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    expect(find.text('Memuat ulang…'), findsOneWidget);
    expect(find.text('Gunung Prau'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Gagal memuat ulang.'), findsNothing);
  });

  testWidgets('photos taken on one day still have different names', (tester) async {
    posts = [for (var i = 0; i < 3; i++) _post('Gunung Prau', '2025-05-28T01:0$i:00.000Z')];
    await pumpScreen(tester);
    for (var i = 1; i <= 3; i++) {
      expect(find.bySemanticsLabel('Foto $i dari 3, Gunung Prau, 28 Mei 2025'), findsOneWidget);
    }
  });

  testWidgets('saved places are one row with their count', (tester) async {
    saved = [
      for (final name in ['Candi Arjuna', 'Kawah Sikidang'])
        {'id': name, 'name': name, 'latitude': 0, 'longitude': 0, 'post_count': 1},
    ];
    posts = [_post('Gunung Prau', '2025-05-28T01:00:00.000Z')];
    await pumpScreen(tester);

    expect(find.text('2 tempat disimpan'), findsOneWidget);
  });

  testWidgets('a new account is told what will appear here', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Bergabung Juni\u00A02025'), findsOneWidget);
    expect(find.text('Belum ada foto'), findsOneWidget);
    expect(find.text('Unggah foto pertama'), findsOneWidget);
  });

  testWidgets('a failed load is not shown as an empty account', (tester) async {
    fail = true;
    await pumpScreen(tester);
    expect(find.text('Fotomu gagal dimuat.'), findsOneWidget);
    expect(find.text('Belum ada foto'), findsNothing);

    fail = false;
    posts = [_post('Gunung Prau', '2025-05-28T01:00:00.000Z')];
    await tester.tap(find.text('Coba lagi'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Gunung Prau'), findsOneWidget);
  });

  testWidgets('settings show the account and sign out', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('tomorrow@contoh.id'), findsOneWidget);

    await tester.tap(find.text('Keluar dari akun'));
    await tester.pumpAndSettle();
    expect(_SignedIn.logouts, 1);
  });

  testWidgets('leaving demo warns that the demo data goes away', (tester) async {
    await pumpScreen(tester, demo: true);
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar dari mode demo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('akan dihapus'), findsOneWidget);
    expect(_SignedIn.logouts, 0);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(_SignedIn.logouts, 0);

    await tester.tap(find.text('Keluar dari mode demo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Keluar'));
    await tester.pumpAndSettle();
    expect(_SignedIn.logouts, 1);
  });

  testWidgets('fits large text and names every control for TalkBack', (tester) async {
    saved = [
      {'id': 'c', 'name': 'Candi Arjuna', 'latitude': 0, 'longitude': 0, 'post_count': 1},
    ];
    posts = [
      for (var i = 1; i <= 5; i++)
        _post('Taman Nasional Bromo Tengger Semeru', '2025-05-0${i}T01:00:00.000Z'),
    ];
    await pumpScreen(tester, textScale: 2);
    expect(tester.takeException(), isNull);

    for (final label in [
      'Buka 1 tempat disimpan',
      'Buka Taman Nasional Bromo Tengger Semeru, 5 foto · 2025',
      'Lihat 2 foto lainnya di Taman Nasional Bromo Tengger Semeru',
    ]) {
      expect(tester.getSemantics(find.bySemanticsLabel(label)), isSemantics(hasTapAction: true),
          reason: label);
    }

    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
