import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/features/post/presentation/providers/upload_provider.dart';
import 'package:tepilog/features/auth/domain/user.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/profile/presentation/providers/my_page_provider.dart';
import 'package:tepilog/features/trending/presentation/providers/trending_provider.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';

/// Holds back its bytes until [release], like a large photo on slow storage.
class _SlowFile extends Fake implements File {
  _SlowFile(this._real);

  final File _real;
  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  String get path => _real.path;

  @override
  Future<Uint8List> readAsBytes() async {
    await _gate.future;
    return _real.readAsBytes();
  }
}

class _SignedIn extends AuthNotifier {
  @override
  AuthState build() => AuthState(
        status: AuthStatus.authenticated,
        user: User(id: 'u', email: 'a@x.id', username: 'a', createdAt: DateTime(2025)),
      );
}

class _NoDemo extends DemoModeNotifier {
  @override
  bool build() => false;
}

void main() {
  // Taken 2025-05-28 05:15:05 according to its EXIF data.
  final dated = File('assets/demo/prau/prau-01.jpg');
  late Directory dir;
  late File undated;
  late ProviderContainer container;
  late List<Map<String, String>> uploads;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('tepilog_provider_');
    undated = File('${dir.path}/a.jpg')..writeAsBytesSync([1, 2, 3]);
    uploads = [];
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
        final form = o.data as FormData;
        uploads.add({
          for (final f in form.fields) f.key: f.value,
          'photo': form.files.single.value.filename!,
        });
        h.reject(DioException(requestOptions: o));
      }));
    container = ProviderContainer(overrides: [dioProvider.overrideWithValue(dio)]);
  });

  tearDown(() {
    container.dispose();
    dir.deleteSync(recursive: true);
  });

  test('a late EXIF read of a replaced photo does not date the new one', () async {
    final notifier = container.read(uploadProvider.notifier);
    final slow = _SlowFile(dated);
    notifier.setImage(slow);
    notifier.setImage(undated);

    slow.release();
    // The same read, started later: once it is done, so is the slow one.
    await PostRepository(Dio()).extractExifDate(dated);
    await pumpEventQueue();

    expect(container.read(uploadProvider).selectedImage, undated);
    expect(container.read(uploadProvider).exifDate, isNull);
  });

  test('upload waits for the EXIF date instead of sending none', () async {
    final notifier = container.read(uploadProvider.notifier);
    final slow = _SlowFile(dated);
    notifier.setImage(slow);

    final upload = notifier.upload(latitude: 0, longitude: 0);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(container.read(uploadProvider).status, UploadStatus.uploading);
    slow.release();
    await upload;

    expect(uploads.single['taken_at'], DateTime(2025, 5, 28, 5, 15, 5).toUtc().toIso8601String());
  });

  test('a photo picked during an upload does not replace the one being sent', () async {
    final notifier = container.read(uploadProvider.notifier);
    final slow = _SlowFile(dated);
    notifier.setImage(slow);

    final upload = notifier.upload(latitude: 0, longitude: 0);
    notifier.setImage(undated);
    slow.release();
    await upload;

    expect(uploads.single['photo'], 'prau-01.jpg');
    expect(uploads.single['taken_at'], isNotNull);
  });

  test('a successful upload reloads Peta, Ramai and Saya', () async {
    final asked = <String>[];
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
        asked.add('${o.method} ${o.path}');
        h.resolve(Response(
          requestOptions: o,
          statusCode: 200,
          data: o.method == 'GET'
              ? []
              : {
                  'id': 'p',
                  'media_url': 'asset:x',
                  'media_type': 'photo',
                  'uploaded_at': '2026-01-01T00:00:00.000Z',
                  'user_id': 'u',
                  'location_id': 'l',
                },
        ));
      }));
    final c = ProviderContainer.test(overrides: [
      dioProvider.overrideWithValue(dio),
      demoModeProvider.overrideWith(_NoDemo.new),
      authProvider.overrideWith(_SignedIn.new),
    ]);
    c.listen(trendingProvider, (_, _) {});
    c.listen(myPageProvider, (_, _) {});
    await c.read(trendingProvider.future);
    await c.read(myPageProvider.future);
    asked.clear();

    c.read(uploadProvider.notifier).setImage(undated);
    await c.read(uploadProvider.notifier).upload(latitude: 0, longitude: 0);
    await c.read(trendingProvider.future);
    await c.read(myPageProvider.future);

    expect(asked, containsAll(
        ['GET /locations', 'GET /locations/trending', 'GET /users/me/posts', 'GET /saved']));
  });
}
