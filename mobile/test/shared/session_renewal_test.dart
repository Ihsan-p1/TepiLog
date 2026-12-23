import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tepilog/features/auth/data/token_storage.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

class _NoDemo extends DemoModeNotifier {
  @override
  bool build() => false;
}

class _MemoryTokens extends TokenStorage {
  @override
  String? accessToken;
  @override
  String? refreshToken;

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async => accessToken = refreshToken = null;
}

/// A server with the backend's rules: access tokens "live-N" work, a refresh
/// token works once, and using it again ends every session.
class _Server implements HttpClientAdapter {
  var liveRefresh = 'refresh-1';
  var stolen = false;
  var renewals = 0;
  final revoked = <String>[];
  final sent = <String>[];
  Completer<void>? holdReply;
  Object? strangeRefreshReply;
  Completer<void>? holdRefresh;
  RequestOptions? refreshOptions;

  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    ResponseBody reply(int status, Object data) => ResponseBody.fromString(jsonEncode(data), status,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
    final auth = o.headers['Authorization'] as String?;
    if (o.path == '/auth/refresh') {
      refreshOptions = o;
      renewals++;
      final n = renewals;
      final sent = (o.data as Map)['refreshToken'];
      await holdRefresh?.future;
      if (strangeRefreshReply case final body?) return reply(200, body);
      if (sent != liveRefresh || stolen) {
        stolen = true;
        return reply(401, {'error': 'reuse'});
      }
      liveRefresh = 'refresh-${n + 1}';
      return reply(200, {'accessToken': 'live-$n', 'refreshToken': liveRefresh});
    }
    if (o.path == '/auth/logout') {
      final token = (o.data as Map)['refreshToken'] as String;
      revoked.add(token);
      if (token == liveRefresh) liveRefresh = 'none';
      return reply(200, {});
    }
    sent.add('$auth ${o.method} ${o.path}');
    await holdReply?.future;
    if (auth == null || !auth.startsWith('Bearer live')) return reply(401, {'error': 'expired'});
    if (o.path == '/broken') return reply(500, {'error': 'x'});
    return reply(200, {'path': o.path});
  }

  @override
  void close({bool force = false}) {}
}

/// Runs the real Dio provider, interceptors included.
void main() {
  late _Server server;
  late _MemoryTokens tokens;
  late Dio dio;
  late ProviderContainer container;

  setUp(() {
    server = _Server();
    tokens = _MemoryTokens()
      ..accessToken = 'old'
      ..refreshToken = 'refresh-1';
    container = ProviderContainer.test(overrides: [
      tokenStorageProvider.overrideWithValue(tokens),
      demoModeProvider.overrideWith(_NoDemo.new),
    ]);
    dio = container.read(dioProvider)..httpClientAdapter = server;
  });

  test('requests sent together renew an expired session once', () async {
    final replies = await Future.wait([dio.get('/users/me/posts'), dio.get('/saved')]);

    expect(replies.map((r) => r.data['path']), ['/users/me/posts', '/saved']);
    expect(server.renewals, 1);
    expect(server.stolen, isFalse);
    expect(tokens.refreshToken, 'refresh-2');
  });

  test('a server error after renewing does not sign the user out', () async {
    await expectLater(
      dio.get('/broken'),
      throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 500)),
    );
    expect(tokens.refreshToken, 'refresh-2');
  });

  test('a rejected refresh token ends the session on the phone', () async {
    server.stolen = true;
    await expectLater(dio.get('/saved'), throwsA(isA<DioException>()));
    expect(tokens.hasToken, isFalse);
  });

  test('losing the connection while renewing keeps the session', () async {
    server.holdRefresh = Completer();
    final request = dio.get('/saved');
    final failed = expectLater(request, throwsA(isA<DioException>()));
    await pumpEventQueue();
    server.holdRefresh!.completeError(
        DioException.connectionError(requestOptions: RequestOptions(), reason: 'offline'));
    await failed;
    expect(tokens.refreshToken, 'refresh-1');
  });

  test('a refresh reply that makes no sense fails the request instead of hanging it', () async {
    server.strangeRefreshReply = 'captive portal';
    await expectLater(
      dio.get('/saved').timeout(const Duration(seconds: 2)),
      throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 401)),
    );
    expect(tokens.refreshToken, 'refresh-1');
  });

  test('renewing has the same time limits as other requests', () async {
    await dio.get('/saved');
    expect(server.refreshOptions!.connectTimeout, const Duration(seconds: 10));
    expect(server.refreshOptions!.receiveTimeout, const Duration(seconds: 10));
  });

  test('a late 401 after a renewal uses the new token without renewing again', () async {
    server.holdReply = Completer();
    final late = dio.get('/users/me/posts');
    await pumpEventQueue();
    final held = server.holdReply!;
    server.holdReply = null;
    await dio.get('/saved');
    held.complete();

    expect((await late).data['path'], '/users/me/posts');
    expect(server.renewals, 1);
  });

  test('an upload is sent again after renewing', () async {
    final form = FormData.fromMap({'photo': MultipartFile.fromBytes([1, 2], filename: 'a.jpg')});
    expect((await dio.post('/posts', data: form)).statusCode, 200);
  });

  test('a rejected renewal signs the user out in the app too', () async {
    server.stolen = true;
    await expectLater(dio.get('/saved'), throwsA(isA<DioException>()));
    expect(container.read(authProvider).status, AuthStatus.unauthenticated);
    expect(container.read(authProvider).error, kSessionExpired);
  });

  group('signing out', () {
    test('during a renewal ends the renewed session and no other', () async {
      server.holdRefresh = Completer();
      final request = dio.get('/saved');
      final failed = expectLater(request, throwsA(isA<DioException>()));
      await pumpEventQueue();
      await container.read(authProvider.notifier).logout();
      await pumpEventQueue();
      server.holdRefresh!.complete();
      await failed;
      await pumpEventQueue();

      expect(tokens.hasToken, isFalse);
      expect(server.stolen, isFalse);
      expect(server.renewals, 1);
      expect(server.liveRefresh, 'none');
    });

    test('and in again: a request of the last user is never sent as the new one', () async {
      server.holdReply = Completer();
      final request = dio.post('/saved/loc-1');
      final failed = expectLater(request, throwsA(isA<DioException>()));
      await pumpEventQueue();
      await tokens.saveTokens(accessToken: 'live-b', refreshToken: 'refresh-b');
      server.holdReply!.complete();
      await failed;

      expect(server.sent, ['Bearer old POST /saved/loc-1']);
      expect(server.renewals, 0);
    });

    test('and in again: the new user does not wait for the renewal of the last one', () async {
      server.holdRefresh = Completer();
      final old = expectLater(dio.get('/users/me'), throwsA(isA<DioException>()));
      await pumpEventQueue();
      await tokens.saveTokens(accessToken: 'old-b', refreshToken: 'refresh-b');
      final next = dio.get('/saved');
      await pumpEventQueue();
      expect(server.renewals, 2);

      server.liveRefresh = 'refresh-b';
      server.stolen = false;
      server.holdRefresh!.complete();
      await old;
      await next.catchError((_) => Response(requestOptions: RequestOptions()));
      expect(tokens.refreshToken, isNot('refresh-1'));
    });
  });
}
