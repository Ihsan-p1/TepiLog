import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/map/presentation/widgets/place_row.dart';
import 'package:tepilog/features/trending/presentation/screens/trending_screen.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';

class _NoDemo extends DemoModeNotifier {
  @override
  bool build() => false;
}

Map<String, dynamic> _place(String name, {int recent = 0, int photos = 1, double distance = 2000}) => {
      'id': name,
      'name': name,
      'latitude': -7.1867,
      'longitude': 109.9228,
      'post_count': photos,
      'recent_posts': recent,
      'distance': distance,
      'cover_url': 'asset:assets/demo/prau/prau-01.jpg',
      'first_taken_at': '2019-08-17T00:00:00.000Z',
      'last_taken_at': '2025-05-28T00:00:00.000Z',
    };

void main() {
  late List<Map<String, dynamic>> places;
  late List<Map<String, dynamic>> queries;
  late bool fail;

  setUp(() {
    places = [];
    queries = [];
    fail = false;
  });

  Future<ProviderContainer> pumpScreen(WidgetTester tester,
      {double textScale = 1, double width = 411}) async {
    tester.view.physicalSize = Size(width * 2.625, 2400);
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
        queries.add(o.queryParameters);
        fail
            ? h.reject(DioException(requestOptions: o, type: DioExceptionType.connectionError))
            : h.resolve(Response(requestOptions: o, data: places, statusCode: 200));
      }));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        demoModeProvider.overrideWith(_NoDemo.new),
        photoSchemeProvider.overrideWith((ref, key) async => null),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const TrendingScreen()),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    return ProviderScope.containerOf(tester.element(find.byType(TrendingScreen)));
  }

  testWidgets('ranks places with new photos, then lists the quiet ones', (tester) async {
    places = [
      _place('Gunung Prau', recent: 12),
      _place('Telaga Warna', recent: 7, distance: 6200),
      _place('Bukit Sikunir', recent: 1, distance: 400),
      _place('Candi Arjuna'),
    ];
    await pumpScreen(tester);

    expect(find.text('Foto baru 7 hari terakhir, 50\u00A0km dari tengah peta'), findsOneWidget);
    expect(find.text('12 foto baru · 2\u00A0km'), findsOneWidget);
    expect(find.text('7 foto baru · 6\u00A0km'), findsOneWidget);
    expect(find.text('1 foto baru · kurang dari 1\u00A0km'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    // One new photo somewhere must not hide the other places.
    expect(find.text('Foto terbanyak di sekitar sini'), findsOneWidget);
    expect(find.text('Candi Arjuna'), findsOneWidget);
    expect(find.text('4'), findsNothing);
    expect(find.text('Buka Peta'), findsNothing);
  });

  testWidgets('a quiet week lists the places with the most photos instead', (tester) async {
    places = [_place('Gunung Prau', photos: 20), _place('Candi Arjuna', photos: 3)];
    await pumpScreen(tester);

    expect(find.text('Belum ada foto baru 7 hari terakhir, 50\u00A0km dari tengah peta'), findsOneWidget);
    expect(find.text('Foto terbanyak di sekitar sini'), findsOneWidget);
    expect(find.text('20 foto · 2019–2025'), findsOneWidget);
    expect(find.text('Buka Peta'), findsOneWidget);
  });

  testWidgets('an area without photos says so and offers the map', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Belum ada foto dalam 50\u00A0km dari tengah peta'), findsOneWidget);
    expect(find.text('Foto terbanyak di sekitar sini'), findsNothing);
    expect(find.text('Buka Peta'), findsOneWidget);
  });

  testWidgets('follows the map, not a fixed city', (tester) async {
    final container = await pumpScreen(tester);
    container.read(mapProvider.notifier).updateCameraPosition(const LatLng(-7.1867, 109.9228));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(queries.last, {'lat': -7.1867, 'lng': 109.9228});

    // A nudge of a few metres does not spend data on a new request.
    final sent = queries.length;
    container.read(mapProvider.notifier).updateCameraPosition(const LatLng(-7.1868, 109.9228));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(queries, hasLength(sent));
  });

  testWidgets('a failed load says so and can retry', (tester) async {
    fail = true;
    await pumpScreen(tester);
    expect(find.text('Daftar ini gagal dimuat.'), findsOneWidget);

    fail = false;
    places = [_place('Gunung Prau', recent: 1)];
    await tester.tap(find.text('Coba lagi'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Gunung Prau'), findsOneWidget);
    expect(find.text('Daftar ini gagal dimuat.'), findsNothing);
  });

  testWidgets('a failed refresh of the same area keeps the list', (tester) async {
    places = [_place('Gunung Prau', recent: 1)];
    await pumpScreen(tester);
    fail = true;
    await tester.fling(find.text('Ramai'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Gunung Prau'), findsOneWidget);
    expect(find.text('Gagal memuat ulang.'), findsOneWidget);
  });

  testWidgets('nothing of the last area stays after the map moved', (tester) async {
    final container = await pumpScreen(tester);
    expect(find.textContaining('Belum ada foto dalam'), findsOneWidget);

    fail = true;
    container.read(mapProvider.notifier).updateCameraPosition(const LatLng(-7.1867, 109.9228));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('Belum ada foto dalam'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Daftar ini gagal dimuat.'), findsOneWidget);
    expect(find.textContaining('Belum ada foto dalam'), findsNothing);
  });

  testWidgets('names in the list are never cut, also on a small phone', (tester) async {
    places = [
      _place('Taman Nasional Gunung Gede Pangrango', recent: 2),
      _place('Taman Nasional Bromo Tengger Semeru', recent: 1),
    ];
    for (final scale in [1.0, 1.3, 2.0]) {
      await pumpScreen(tester, textScale: scale, width: 360);
      final texts = find.descendant(of: find.byType(PlaceRow), matching: find.byType(RichText));
      for (final paragraph in tester.renderObjectList<RenderParagraph>(texts)) {
        expect(paragraph.didExceedMaxLines, isFalse,
            reason: '${paragraph.text.toPlainText()} at $scale');
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('list rows load small photos', (tester) async {
    places = [
      for (final name in ['a', 'b'])
        _place(name, recent: 1)
          ..['cover_url'] = 'https://res.cloudinary.com/x/image/upload/v1/$name.jpg',
    ];
    await pumpScreen(tester);
    final row = tester.widget<Image>(
        find.descendant(of: find.byType(PlaceRow), matching: find.byType(Image)));
    expect((row.image as NetworkImage).url, contains('w_360,h_360'));
  });

  testWidgets('fits large text and every place can be opened by TalkBack', (tester) async {
    places = [
      _place('Gunung Prau', recent: 12),
      _place('Taman Nasional Bromo Tengger Semeru', recent: 7, distance: 6200),
    ];
    await pumpScreen(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    for (final label in [
      'Peringkat 1, Gunung Prau, 12 foto baru · 2\u00A0km',
      'Peringkat 2, Taman Nasional Bromo Tengger Semeru, 7 foto baru · 6\u00A0km',
    ]) {
      expect(tester.getSemantics(find.bySemanticsLabel(label)), isSemantics(hasTapAction: true));
    }
  });
}
