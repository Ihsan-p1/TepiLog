import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tepilog/features/post/data/photo_cleaner.dart';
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

  /// The cleaner needs a phone; this one returns the name of the photo.
  late Future<Uint8List> Function(File) clean;
  late Object Function(RequestOptions) refusal;

  setUp(() {
    clean = (photo) async => utf8.encode(photo.path.split(RegExp(r'[/\\]')).last);
    refusal = (o) => DioException(requestOptions: o);
    dir = Directory.systemTemp.createTempSync('tepilog_provider_');
    undated = File('${dir.path}/a.jpg')..writeAsBytesSync([1, 2, 3]);
    uploads = [];
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) async {
        final form = o.data as FormData;
        final photo = form.files.single.value;
        uploads.add({
          for (final f in form.fields) f.key: f.value,
          'photo': utf8.decode([await for (final chunk in photo.finalize()) ...chunk]),
          'type': '${photo.contentType}',
          'filename': photo.filename!,
        });
        h.reject(refusal(o) as DioException);
      }));
    container = ProviderContainer(overrides: [
      dioProvider.overrideWithValue(dio),
      photoCleanerProvider.overrideWithValue((photo) => clean(photo)),
    ]);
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

  test('a failed upload keeps the photo and says what happened', () async {
    final notifier = container.read(uploadProvider.notifier)..setImage(undated);
    expect(await notifier.upload(latitude: 0, longitude: 0), isNull);

    final state = container.read(uploadProvider);
    expect(state.status, UploadStatus.error);
    expect(state.selectedImage, undated);
    expect(state.error, contains('terputus'));
  });

  test('a photo the phone clears from its cache after the pick is still sent', () async {
    final copy = dated.copySync('${dir.path}/picked.jpg');
    clean = (photo) => photo.readAsBytes().then((_) => utf8.encode('clean'));
    final notifier = container.read(uploadProvider.notifier)..setImage(copy);
    await pumpEventQueue();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    copy.deleteSync();
    await notifier.upload(latitude: 0, longitude: 0);

    expect(uploads.single['photo'], 'clean');
    expect(uploads.single['taken_at'], isNotNull);
  });

  test('only the cleaned photo leaves the phone, under a neutral name', () async {
    clean = (photo) async => utf8.encode('clean');
    final notifier = container.read(uploadProvider.notifier)..setImage(dated);
    await notifier.upload(latitude: 0, longitude: 0);

    expect(uploads.single, containsPair('photo', 'clean'));
    expect(uploads.single, containsPair('type', 'image/jpeg'));
    expect(uploads.single, containsPair('filename', 'foto.jpg'));
  });

  test('a photo that cannot be cleaned is not sent', () async {
    clean = (_) async => throw UnreadablePhoto();
    final notifier = container.read(uploadProvider.notifier)..setImage(dated);
    await notifier.upload(latitude: 0, longitude: 0);

    expect(uploads, isEmpty);
    expect(container.read(uploadProvider).error, contains('tidak bisa dibaca'));
  });

  test('a retry keeps the id, another photo gets its own', () async {
    final notifier = container.read(uploadProvider.notifier)..setImage(undated);
    await notifier.upload(latitude: 0, longitude: 0);
    await notifier.upload(latitude: 0, longitude: 0);
    notifier.setImage(dated);
    await notifier.upload(latitude: 0, longitude: 0);

    final ids = [for (final u in uploads) u['id']!];
    expect(ids[0], ids[1]);
    expect(ids[2], isNot(ids[0]));
    expect(
      ids[0],
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
    );
  });

  for (final (status, data, message) in [
    (400, {'error': 'Tanggal foto tidak valid'}, 'Tanggal foto tidak valid.'),
    (429, {'error': 'Terlalu banyak request'}, 'Terlalu banyak request.'),
    (413, '<html>', 'Foto ini terlalu besar. Coba pilih foto lain.'),
    (500, {'error': 'x'}, 'Server sedang bermasalah. Foto dan isiannya masih ada di sini.'),
  ]) {
    test('says what a $status means', () async {
      refusal = (o) => DioException.badResponse(
            statusCode: status,
            requestOptions: o,
            response: Response(requestOptions: o, statusCode: status, data: data),
          );
      final notifier = container.read(uploadProvider.notifier)..setImage(undated);
      await notifier.upload(latitude: 0, longitude: 0);
      expect(container.read(uploadProvider).error, message);
    });
  }

  test('a cancelled upload is dropped without an error', () async {
    final notifier = container.read(uploadProvider.notifier);
    final slow = _SlowFile(dated);
    notifier.setImage(slow);
    final upload = notifier.upload(latitude: 0, longitude: 0);
    notifier.reset();
    slow.release();

    expect(await upload, isNull);
    expect(uploads, isEmpty);
    expect(container.read(uploadProvider).status, UploadStatus.idle);
  });

  test('signing out stops an upload and keeps its photo from the next user', () async {
    CancelToken? token;
    final reached = Completer<void>();
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
        token = o.cancelToken;
        reached.complete(); // Never answers.
      }));
    final c = ProviderContainer.test(overrides: [
      dioProvider.overrideWithValue(dio),
      demoModeProvider.overrideWith(_NoDemo.new),
      photoCleanerProvider.overrideWithValue(clean),
    ]);
    c.listen(uploadProvider, (_, _) {});
    final notifier = c.read(uploadProvider.notifier)..setImage(undated);
    final upload = notifier.upload(latitude: 0, longitude: 0);
    await reached.future;

    c.invalidate(uploadProvider);
    expect(c.read(uploadProvider).status, UploadStatus.idle);
    expect(token!.isCancelled, isTrue);
    expect(await upload, isNull);
    expect(c.read(uploadProvider).status, UploadStatus.idle);
    expect(c.read(uploadProvider).error, isNull);
  });

  test('signing out during the EXIF read sends nothing', () async {
    final slow = _SlowFile(dated);
    final notifier = container.read(uploadProvider.notifier)..setImage(slow);
    final upload = notifier.upload(latitude: 0, longitude: 0);
    container.invalidate(uploadProvider);
    container.read(uploadProvider);
    slow.release();

    expect(await upload, isNull);
    expect(uploads, isEmpty);
    expect(container.read(uploadProvider).exifDate, isNull);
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
      photoCleanerProvider.overrideWithValue(clean),
    ]);
    c.listen(trendingProvider, (_, _) {});
    c.listen(myPageProvider, (_, _) {});
    await c.read(trendingProvider.future);
    await c.read(myPageProvider.future);
    asked.clear();

    c.read(uploadProvider.notifier).setImage(undated);
    final post = await c.read(uploadProvider.notifier).upload(latitude: 0, longitude: 0);
    expect(post!.id, 'p');
    // The next visit starts without this photo.
    expect(c.read(uploadProvider).selectedImage, isNull);
    await c.read(trendingProvider.future);
    await c.read(myPageProvider.future);

    expect(asked, containsAll(
        ['GET /locations', 'GET /locations/trending', 'GET /users/me/posts', 'GET /saved']));
  });
}
