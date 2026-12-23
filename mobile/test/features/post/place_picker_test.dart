import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/post/presentation/screens/place_picker_screen.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';

const _prau = LatLng(-7.1867, 109.9228);

Map<String, dynamic> _place(String name, {int photos = 20, double? distance}) => {
  'id': name,
  'name': name,
  'latitude': -7.1867,
  'longitude': 109.9228,
  'post_count': photos,
  'distance': distance,
  'cover_url': null,
  'first_taken_at': photos == 0 ? null : '2019-05-28T00:00:00.000Z',
  'last_taken_at': photos == 0 ? null : '2025-05-28T00:00:00.000Z',
};

void main() {
  /// Answers '/locations' and '/locations/search'; null fails the request.
  late FutureOr<List<Map<String, dynamic>>?> Function(RequestOptions) answer;
  late List<RequestOptions> sent;
  late ValueChanged<LatLng> move;
  late VoidCallback startMoving;
  PickedPlace? picked;
  late DioException Function(RequestOptions) refusal;

  setUp(() {
    refusal = (o) => DioException.connectionError(requestOptions: o, reason: 'x');
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpPicker(WidgetTester tester, {double textScale = 1, Size? size}) async {
    tester.view.physicalSize = (size ?? const Size(411, 914)) * 2.625;
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    sent = [];
    picked = null;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) async {
            sent.add(o);
            final data = await answer(o);
            data == null
                ? h.reject(refusal(o))
                : h.resolve(Response(requestOptions: o, statusCode: 200, data: data));
          },
        ),
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(dio),
          photoSchemeProvider.overrideWith((ref, key) async => null),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => picked = await Navigator.of(context).push<PickedPlace>(
                MaterialPageRoute(
                  builder: (_) => PlacePickerScreen(
                    start: _prau,
                    photoUrl: 'asset:assets/demo/prau/prau-01.jpg',
                    map: (onMoving, onMoved) {
                      startMoving = onMoving;
                      move = onMoved;
                      return const SizedBox.expand(key: ValueKey('map'));
                    },
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  Finder use() => find.widgetWithText(FilledButton, 'Pakai tempat ini');

  testWidgets('a point at a known place says that the photo joins it', (tester) async {
    answer = (o) => [_place('Gunung Prau', distance: 20.4)];
    await pumpPicker(tester);

    expect(sent.single.queryParameters, {'lat': -7.1867, 'lng': 109.9228, 'radius': 50.0});
    expect(find.text('Gunung Prau'), findsOneWidget);
    expect(
      find.textContaining('20\u00A0m dari Gunung Prau, jadi fotomu masuk ke sana.'),
      findsOneWidget,
    );
    expect(find.text('Nama tempat'), findsNothing);

    await tester.tap(use());
    await settle(tester);
    expect(picked!.existing!.id, 'Gunung Prau');
  });

  testWidgets('a new point needs a name', (tester) async {
    answer = (o) => [];
    await pumpPicker(tester);
    expect(find.text('Tempat baru'), findsOneWidget);
    expect(tester.widget<FilledButton>(use()).onPressed, isNull);

    await tester.enterText(find.widgetWithText(TextField, 'Nama tempat'), '  Patak Banteng ');
    await tester.pump();
    await tester.tap(use());
    await settle(tester);
    expect(picked!.name, 'Patak Banteng');
    expect(picked!.existing, isNull);
    expect(picked!.point, _prau);
  });

  testWidgets('the last point wins, and a resized map is not a move', (tester) async {
    final slow = Completer<List<Map<String, dynamic>>>();
    answer = (o) => o.queryParameters['lat'] == -7.1867 ? slow.future : [];
    await pumpPicker(tester);
    expect(find.text('Memeriksa titik ini'), findsOneWidget);
    expect(tester.widget<FilledButton>(use()).onPressed, isNull);

    move(const LatLng(-7.2, 109.9));
    await settle(tester);
    slow.complete([_place('Gunung Prau', distance: 5)]);
    await settle(tester);
    expect(find.text('Tempat baru'), findsOneWidget);
    expect(find.text('Gunung Prau'), findsNothing);

    move(const LatLng(-7.200001, 109.900001));
    await settle(tester);
    expect(sent, hasLength(2));
  });

  testWidgets('the point cannot be used while the map moves', (tester) async {
    answer = (o) => [_place('Gunung Prau', distance: 5)];
    await pumpPicker(tester);
    expect(tester.widget<FilledButton>(use()).onPressed, isNotNull);

    startMoving();
    await tester.pump();
    expect(tester.widget<FilledButton>(use()).onPressed, isNull);
    // Let go where it was: nothing to check again.
    move(_prau);
    await tester.pump();
    expect(tester.widget<FilledButton>(use()).onPressed, isNotNull);
    expect(sent, hasLength(1));
  });

  testWidgets('only the last of quick moves is checked, and the name stays', (tester) async {
    answer = (o) => [];
    await pumpPicker(tester);
    final name = find.widgetWithText(TextField, 'Nama tempat');
    await tester.enterText(name, 'Patak Banteng');
    for (final lat in [-7.21, -7.22, -7.23]) {
      move(LatLng(lat, 109.9));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Memeriksa titik ini'), findsOneWidget);
      expect(name, findsOneWidget);
    }
    await settle(tester);
    expect(sent.map((o) => o.queryParameters['lat']), [-7.1867, -7.23]);
    expect(find.text('Patak Banteng'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('the point moves without a drag, by screen reader or arrow keys', (tester) async {
    answer = (o) => [];
    await pumpPicker(tester);
    double lat() => sent.last.queryParameters['lat'] as double;
    double lng() => sent.last.queryParameters['lng'] as double;

    final pin = tester.getSemantics(find.bySemanticsLabel('Titik foto, di tengah peta'));
    int id(String label) =>
        CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label));
    expect(
      pin.getSemanticsData().customSemanticsActionIds,
      containsAll([
        for (final to in ['utara', 'selatan', 'timur', 'barat']) id('Geser 25 meter ke $to'),
      ]),
    );
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.customAction,
        nodeId: pin.id,
        viewId: tester.view.viewId,
        arguments: id('Geser 25 meter ke utara'),
      ),
    );
    await settle(tester);
    expect(lat(), closeTo(-7.1867 + 25 / 111320, 1e-6));
    expect(lng(), 109.9228);

    Focus.of(tester.element(find.byKey(const ValueKey('pin')))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);
    expect(lng(), greaterThan(109.9229));
  });

  testWidgets('the dot of the pin is on the point', (tester) async {
    answer = (o) => [];
    await pumpPicker(tester);
    final map = tester.getRect(find.byKey(const ValueKey('map')));
    final dot = tester.getCenter(find.byKey(const ValueKey('dot')));
    expect(dot.dx, closeTo(map.center.dx, 0.1));
    // The map runs on 28 behind the sheet; the camera keeps to the part above.
    expect(dot.dy, closeTo(map.top + (map.height - 28) / 2, 0.1));
  });

  testWidgets('a keyboard passes the search without opening it', (tester) async {
    answer = (o) => [];
    await pumpPicker(tester);
    final field = tester.widget<TextField>(find.widgetWithText(TextField, 'Cari tempat'));
    field.focusNode!.requestFocus();
    await settle(tester);
    expect(use().hitTestable(), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Cari tempat'), 'pos');
    await settle(tester);
    expect(use().hitTestable(), findsNothing);
    Focus.of(tester.element(find.text('Tandai titiknya di peta'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(use().hitTestable(), findsOneWidget);
    expect(field.focusNode!.hasFocus, isFalse);
  });

  testWidgets('the search keeps its name once something is typed', (tester) async {
    answer = (o) => [];
    await pumpPicker(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Cari tempat'), 'pos');
    await settle(tester);
    expect(find.bySemanticsLabel('Cari tempat'), findsOneWidget);
  });

  testWidgets('a busy server is not blamed on the connection', (tester) async {
    refusal = (o) => DioException.badResponse(
      statusCode: 429,
      requestOptions: o,
      response: Response(
        requestOptions: o,
        statusCode: 429,
        data: {'error': 'Terlalu banyak request, coba lagi nanti'},
      ),
    );
    answer = (o) => null;
    await pumpPicker(tester);
    expect(find.text('Terlalu banyak request, coba lagi nanti.'), findsOneWidget);
    expect(find.textContaining('koneksi'), findsNothing);
  });

  testWidgets('a point that cannot be checked is not called new', (tester) async {
    List<Map<String, dynamic>>? reply;
    answer = (o) => reply;
    await pumpPicker(tester);
    expect(find.text('Titik ini belum bisa diperiksa'), findsOneWidget);
    expect(use(), findsNothing);

    reply = [_place('Gunung Prau', distance: 5)];
    await tester.tap(find.text('Coba lagi'));
    await settle(tester);
    expect(find.text('Gunung Prau'), findsOneWidget);
  });

  testWidgets('a name finds places after a pause in typing', (tester) async {
    answer = (o) =>
        o.path.endsWith('search') ? [_place('Gunung Prau'), _place('Pos Prau', photos: 0)] : [];
    await pumpPicker(tester);
    sent.clear();
    await tester.enterText(find.widgetWithText(TextField, 'Cari tempat'), 'pr');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.widgetWithText(TextField, 'Cari tempat'), 'prau');
    await settle(tester);

    expect(sent.map((o) => o.queryParameters['q']), ['prau']);
    expect(find.text('20 foto · 2019–2025'), findsOneWidget);
    expect(find.text('Belum ada foto'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Pilih Gunung Prau, 20 foto · 2019–2025'));
    await settle(tester);
    expect(picked!.existing!.name, 'Gunung Prau');
  });

  testWidgets('a late answer to an older name is ignored', (tester) async {
    final old = Completer<List<Map<String, dynamic>>>();
    answer = (o) => switch (o.queryParameters['q']) {
      'prau' => old.future,
      'dieng' => [_place('Dieng')],
      _ => [],
    };
    await pumpPicker(tester);
    final search = find.widgetWithText(TextField, 'Cari tempat');
    await tester.enterText(search, 'prau');
    await tester.pump(const Duration(milliseconds: 400));
    // The answer comes while the next name is still being typed.
    await tester.enterText(search, 'dieng');
    old.complete([_place('Gunung Prau')]);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Gunung Prau'), findsNothing);

    await settle(tester);
    expect(find.text('Dieng'), findsOneWidget);
    expect(find.text('Gunung Prau'), findsNothing);
  });

  testWidgets('results stay while the next name is looked up', (tester) async {
    final next = Completer<List<Map<String, dynamic>>>();
    answer = (o) => switch (o.queryParameters['q']) {
      'prau' => [_place('Gunung Prau')],
      'prau s' => next.future,
      _ => [],
    };
    await pumpPicker(tester);
    final search = find.widgetWithText(TextField, 'Cari tempat');
    await tester.tap(search);
    await settle(tester);
    expect(find.text('Tidak tahu namanya?'), findsOneWidget);
    await tester.enterText(search, 'prau');
    // The keyboard's search key does not wait for the pause.
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('Gunung Prau'), findsOneWidget);
    expect(find.text('Tidak ada di daftar?'), findsOneWidget);

    await tester.enterText(search, 'prau s');
    await settle(tester);
    expect(find.text('Gunung Prau'), findsOneWidget);
    expect(find.text('Tidak ada di daftar?'), findsNothing);
    next.complete([]);
    await settle(tester);
    expect(find.text('Gunung Prau'), findsNothing);
    expect(sent.where((o) => o.path.endsWith('search')), hasLength(2));
  });

  testWidgets('a name that is not there can be marked on the map', (tester) async {
    answer = (o) => [];
    await pumpPicker(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Cari tempat'), 'Patak Banteng');
    await settle(tester);
    expect(find.text('Tidak ada tempat bernama “Patak Banteng”.'), findsOneWidget);

    await tester.tap(find.text('Tandai titiknya di peta'));
    await settle(tester);
    await tester.tap(use());
    await settle(tester);
    expect(picked!.name, 'Patak Banteng');
  });

  testWidgets('back closes the search first; a failed search says so', (tester) async {
    answer = (o) => o.path.endsWith('search') ? null : [];
    await pumpPicker(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Cari tempat'), 'prau');
    await settle(tester);
    expect(find.textContaining('Pencarian gagal'), findsOneWidget);
    expect(find.textContaining('Tidak ada tempat'), findsNothing);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.textContaining('Pencarian gagal'), findsNothing);
    expect(find.text('Tempat baru'), findsOneWidget);
  });

  for (final (name, size) in [
    ('small', const Size(320, 640)),
    ('landscape', const Size(800, 360)),
  ]) {
    testWidgets('fits large text on a $name screen, keyboard open too', (tester) async {
      answer = (o) => [];
      await pumpPicker(tester, textScale: 2, size: size);
      expect(tester.takeException(), isNull);
      tester.view.viewInsets = const FakeViewPadding(bottom: 500);
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(use());

      // The first line of the results is clear of the search field.
      final search = find.widgetWithText(TextField, 'Cari tempat');
      await tester.tap(search);
      await settle(tester);
      expect(
        tester.getTopLeft(find.textContaining('minimal 2 huruf')).dy,
        greaterThan(tester.getBottomLeft(search).dy),
      );
    });
  }
}
