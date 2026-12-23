import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive/hive.dart';
import 'package:tepilog/features/auth/data/token_storage.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/demo/data/demo_store.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/post/presentation/providers/upload_provider.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

import 'demo/demo_test_helpers.dart';

/// Signing out must end the session on the server too, not only on the phone.
void main() {
  late DemoStore store;
  late TokenStorage tokens;
  late List<RequestOptions> sent;

  setUp(() async {
    store = await (await TestStoreEnv.create()).open();
    tokens = TokenStorage();
    await tokens.init();
    await tokens.saveTokens(accessToken: 'access-1', refreshToken: 'refresh-1');
    sent = [];
  });

  tearDown(() async => Hive.close());

  ProviderContainer container(
      void Function(RequestOptions, RequestInterceptorHandler) answer) {
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
        sent.add(o);
        answer(o, h);
      }));
    return ProviderContainer.test(overrides: [
      demoStoreProvider.overrideWithValue(store),
      tokenStorageProvider.overrideWithValue(tokens),
      dioProvider.overrideWithValue(dio),
    ]);
  }

  void ok(RequestOptions o, RequestInterceptorHandler h, [Object? data]) =>
      h.resolve(Response(requestOptions: o, statusCode: 200, data: data ?? {}));

  test('logout revokes the session on the server and clears the phone', () async {
    final c = container(ok);
    await c.read(authProvider.notifier).logout();
    await pumpEventQueue();

    expect(tokens.hasToken, isFalse);
    expect(c.read(authProvider).status, AuthStatus.unauthenticated);
    expect(sent.single.path, '/auth/logout');
    expect(sent.single.data, {'refreshToken': 'refresh-1'});
    expect(sent.single.headers.containsKey('Authorization'), isFalse);
  });

  test('signing out does not wait for the server', () async {
    final c = container((o, h) {}); // Never answers.
    await c.read(authProvider.notifier).logout().timeout(const Duration(seconds: 1));
    expect(c.read(authProvider).status, AuthStatus.unauthenticated);
  });

  test('the next user finds neither the picked photo nor the map area', () async {
    final c = container(ok);
    c.read(uploadProvider.notifier).setImage(File('assets/demo/prau/prau-01.jpg'));
    c.read(mapProvider.notifier).updateCameraPosition(const LatLng(1, 2));
    await c.read(authProvider.notifier).logout();

    expect(c.read(uploadProvider).selectedImage, isNull);
    expect(c.read(mapProvider).cameraPosition, isNot(const LatLng(1, 2)));
  });

  test('signing in writes no token to the device log', () async {
    final log = <String?>[];
    final before = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add(message);
    addTearDown(() => debugPrint = before);
    final c = container((o, h) => ok(o, h, {
          'user': {
            'id': 'u',
            'email': 'a@x.id',
            'username': 'a',
            'avatar_url': null,
            'created_at': '2025-01-01T00:00:00.000Z',
          },
          'accessToken': 'secret-a',
          'refreshToken': 'secret-r',
        }));
    await c.read(authProvider.notifier).login(email: 'a@x.id', password: 'x');
    await c.read(authProvider.notifier).register(email: 'a@x.id', password: 'x', username: 'a');

    expect(c.read(authProvider).status, AuthStatus.authenticated);
    expect(log.join(), isNot(contains('secret')));
  });

  test('without a connection the phone still signs out', () async {
    final c = container((o, h) => h.reject(
        DioException.connectionError(requestOptions: o, reason: 'offline', error: const SocketException('x'))));
    await c.read(authProvider.notifier).logout();
    await pumpEventQueue();

    expect(sent, hasLength(1));
    expect(tokens.hasToken, isFalse);
    expect(c.read(authProvider).status, AuthStatus.unauthenticated);
  });

  test('entering demo ends the real session on the server too', () async {
    final c = container(ok);
    await c.read(authProvider.notifier).enterDemo();
    await pumpEventQueue();

    expect(sent.single.path, '/auth/logout');
    expect(c.read(authProvider).user?.username, 'demo');
  });

  test('leaving demo asks the server nothing', () async {
    await tokens.clear();
    final c = container(ok);
    await c.read(authProvider.notifier).enterDemo();
    await c.read(authProvider.notifier).logout();
    await pumpEventQueue();

    expect(sent, isEmpty);
    expect(c.read(demoModeProvider), isFalse);
    expect(c.read(authProvider).status, AuthStatus.unauthenticated);
  });
}
