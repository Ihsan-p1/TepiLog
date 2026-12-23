import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/features/post/presentation/providers/upload_provider.dart';
import 'package:tepilog/features/post/presentation/screens/place_picker_screen.dart';
import 'package:tepilog/features/post/presentation/screens/upload_screen.dart';
import 'package:tepilog/features/post/presentation/widgets/upload_fields.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';

class _NoDemo extends DemoModeNotifier {
  @override
  bool build() => false;
}

/// The page with the sending replaced; the provider has its own tests.
class _Upload extends UploadNotifier {
  static Completer<PostModel?>? sending;
  static Map<String, Object?>? sent;

  void show(UploadState next) => state = next;

  @override
  void setImage(File image) => state = UploadState(selectedImage: image);

  @override
  Future<PostModel?> upload({
    required double latitude,
    required double longitude,
    String? caption,
    String? locationName,
  }) async {
    sent = {'lat': latitude, 'lng': longitude, 'caption': caption, 'name': locationName};
    state = state.copyWith(status: UploadStatus.uploading, progress: 0.624);
    final post = await sending!.future;
    if (post != null) state = UploadState();
    return post;
  }
}

final _prau = Location(
  id: 'prau',
  name: 'Gunung Prau',
  latitude: -7.1,
  longitude: 109.9,
  postCount: 20,
);

void main() {
  final photo = File('assets/demo/prau/prau-01.jpg');
  late ProviderContainer container;

  _Upload notifier() => container.read(uploadProvider.notifier) as _Upload;

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpUpload(
    WidgetTester tester, {
    UploadState? state,
    double textScale = 1,
    Size? size,
  }) async {
    tester.view.physicalSize = (size ?? const Size(411, 914)) * 2.625;
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    _Upload.sending = Completer();
    _Upload.sent = null;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) => h.resolve(Response(requestOptions: o, statusCode: 200, data: [])),
        ),
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          uploadProvider.overrideWith(_Upload.new),
          dioProvider.overrideWithValue(dio),
          demoModeProvider.overrideWith(_NoDemo.new),
          photoSchemeProvider.overrideWith((ref, key) async => null),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, _) => Scaffold(
                  body: TextButton(
                    onPressed: () => context.push('/upload'),
                    child: const Text('open'),
                  ),
                ),
              ),
              GoRoute(path: '/upload', builder: (_, _) => const UploadScreen()),
              GoRoute(
                path: '/location/:id',
                name: 'location-detail',
                builder: (_, state) => Scaffold(body: Text('place ${state.pathParameters['id']}')),
              ),
            ],
          ),
        ),
      ),
    );
    container = ProviderScope.containerOf(tester.element(find.text('open')));
    container.listen(uploadProvider, (_, _) {});
    if (state != null) notifier().show(state);
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  /// Picks [place] as if it came back from the picker.
  Future<void> choose(WidgetTester tester, PickedPlace place) async {
    await tester.tap(find.byType(PlaceField));
    await settle(tester);
    Navigator.of(tester.element(find.byType(PlacePickerScreen))).pop(place);
    await settle(tester);
  }

  Finder button(String label) => find.widgetWithText(FilledButton, label);

  testWidgets('without a photo it offers the two ways to one, and closes at once', (tester) async {
    await pumpUpload(tester);
    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Kamera'), findsOneWidget);
    expect(button('Unggah'), findsNothing);

    await tester.tap(find.byTooltip('Tutup'));
    await settle(tester);
    expect(find.byType(UploadScreen), findsNothing);
  });

  testWidgets('says when the photo was taken, or that the file does not', (tester) async {
    await pumpUpload(
      tester,
      state: UploadState(selectedImage: photo, exifDate: DateTime(2019, 8, 17, 5, 40)),
    );
    expect(find.textContaining('Diambil 17 Agu 2019 pukul 05.40'), findsOneWidget);

    notifier().show(UploadState(selectedImage: photo));
    await tester.pump();
    expect(find.text('Tanggal tidak diketahui'), findsOneWidget);
    expect(find.textContaining('“Tanpa tanggal”'), findsOneWidget);
    expect(find.textContaining('2019'), findsNothing);
  });

  testWidgets('uploads once a place is chosen, then tells where the photo went', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    expect(tester.widget<FilledButton>(button('Unggah')).onPressed, isNull);

    await choose(tester, PickedPlace.existing(_prau));
    expect(find.text('Bergabung dengan 20 foto lain'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  Kabut turun. ');
    await tester.tap(button('Unggah'));
    await tester.pump();
    expect(_Upload.sent, {
      'lat': -7.1,
      'lng': 109.9,
      'caption': 'Kabut turun.',
      'name': 'Gunung Prau',
    });
    expect(find.text('Mengunggah 62%'), findsOneWidget);

    _Upload.sending!.complete(
      PostModel(
        id: 'p',
        mediaUrl: 'asset:x',
        mediaType: 'photo',
        uploadedAt: DateTime(2026),
        userId: 'u',
        locationId: 'prau',
      ),
    );
    await settle(tester);
    expect(find.byType(UploadScreen), findsNothing);
    expect(find.text('Foto masuk ke Gunung Prau'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Foto masuk ke Gunung Prau'), findsNothing);
  });

  testWidgets('Lihat opens the place the photo was stored in', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    await choose(tester, PickedPlace.existing(_prau));
    await tester.tap(button('Unggah'));
    await tester.pump();
    _Upload.sending!.complete(
      PostModel(
        id: 'p',
        mediaUrl: 'asset:x',
        mediaType: 'photo',
        uploadedAt: DateTime(2026),
        userId: 'u',
        // The server may have found a nearer place.
        locationId: 'elsewhere',
        location: PostLocation(id: 'elsewhere', name: 'Pos 3', latitude: 0, longitude: 0),
      ),
    );
    await settle(tester);
    expect(find.text('Foto masuk ke Pos 3'), findsOneWidget);
    await tester.tap(find.text('Lihat'));
    await settle(tester);
    expect(find.text('place elsewhere'), findsOneWidget);
    expect(container.read(uploadProvider).selectedImage, isNull);
  });

  testWidgets('a failed upload keeps everything and can be tried again', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    await choose(tester, const PickedPlace.fresh(LatLng(1, 2), 'Patak Banteng'));
    expect(find.text('Tempat baru'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Kabut');

    notifier().show(
      UploadState(selectedImage: photo, status: UploadStatus.error, error: 'Unggahan terputus.'),
    );
    await tester.pump();
    expect(find.text('Unggahan terputus.'), findsOneWidget);
    expect(find.text('Patak Banteng'), findsOneWidget);
    expect(find.text('Kabut'), findsOneWidget);
    expect(tester.widget<FilledButton>(button('Coba lagi')).onPressed, isNotNull);
  });

  testWidgets('a screen reader hears each step of an upload once', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    void sending(double progress) => notifier().show(
      UploadState(selectedImage: photo, status: UploadStatus.uploading, progress: progress),
    );
    for (final (progress, label) in [
      (0.1, 'Mengunggah foto'),
      (0.6, 'Mengunggah foto'),
      (1.0, 'Menyimpan foto'),
    ]) {
      sending(progress);
      await tester.pump();
      expect(tester.getSemantics(find.bySemanticsLabel(label)), isSemantics(isLiveRegion: true));
    }
  });

  testWidgets('the caption keeps its name once something is typed', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    await tester.enterText(find.byType(TextField), 'tes');
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('Keterangan')), findsOneWidget);
  });

  testWidgets('says who will see the photo', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    expect(find.text('Semua pengguna TepiLog bisa melihat foto ini.'), findsOneWidget);
  });

  testWidgets('leaving with a photo asks first', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Buang foto ini?'), findsOneWidget);
    // Nothing was filled in, so nothing but the photo goes.
    expect(find.text('Kamu perlu memilih fotonya lagi.'), findsOneWidget);
    await tester.tap(find.text('Lanjut mengisi'));
    await settle(tester);
    expect(find.byType(UploadScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup'));
    await settle(tester);
    await tester.tap(find.text('Buang'));
    await settle(tester);
    expect(find.byType(UploadScreen), findsNothing);
    expect(container.read(uploadProvider).selectedImage, isNull);
  });

  testWidgets('an upload that ends while the question is open closes both', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    await choose(tester, PickedPlace.existing(_prau));
    await tester.tap(button('Unggah'));
    await tester.pump();
    await tester.tap(find.byTooltip('Tutup'));
    await settle(tester);
    expect(find.text('Batalkan unggahan?'), findsOneWidget);
    notifier().show(UploadState(selectedImage: photo, status: UploadStatus.uploading, progress: 1));
    await tester.pump();
    expect(find.text('Tutup halaman ini?'), findsOneWidget);
    expect(find.textContaining('mungkin tetap tersimpan'), findsOneWidget);

    _Upload.sending!.complete(
      PostModel(
        id: 'p',
        mediaUrl: 'asset:x',
        mediaType: 'photo',
        uploadedAt: DateTime(2026),
        userId: 'u',
        locationId: 'prau',
      ),
    );
    await settle(tester);
    expect(find.text('Tutup halaman ini?'), findsNothing);
    expect(find.byType(UploadScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('the picker opens where the map was, then at the chosen place', (tester) async {
    await pumpUpload(tester, state: UploadState(selectedImage: photo));
    container.read(mapProvider.notifier).updateCameraPosition(const LatLng(-7.2, 109.8));
    LatLng start() => tester.widget<PlacePickerScreen>(find.byType(PlacePickerScreen)).start;

    await tester.tap(find.byType(PlaceField));
    await settle(tester);
    expect(start(), const LatLng(-7.2, 109.8));
    Navigator.of(tester.element(find.byType(PlacePickerScreen))).pop(PickedPlace.existing(_prau));
    await settle(tester);

    await tester.tap(find.byType(PlaceField));
    await settle(tester);
    expect(start(), const LatLng(-7.1, 109.9));
  });

  for (final (name, size) in [
    ('small', const Size(320, 640)),
    ('landscape', const Size(800, 360)),
  ]) {
    testWidgets('fits large text on a $name screen', (tester) async {
      await pumpUpload(tester, textScale: 2, size: size);
      expect(tester.takeException(), isNull);
      notifier().show(
        UploadState(selectedImage: photo, status: UploadStatus.error, error: 'Unggahan terputus.'),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Pilih tempat'))),
        isSemantics(hasTapAction: true),
      );
    });
  }
}
