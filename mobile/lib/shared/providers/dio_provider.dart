import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/shared/constants/api_constants.dart';
import 'package:tepilog/features/auth/data/token_storage.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/demo/data/demo_interceptor.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

/// Marks a request that is about a session itself: signing in and out must not
/// use, or renew, the session of whoever is signed in by then.
const kOwnSession = 'ownSession';

/// The refresh token a request was sent under.
const _sentUnder = 'sentUnder';

final dioProvider = Provider<Dio>((ref) {
  // Demo mode: every request is answered locally; no token or refresh logic.
  if (ref.watch(demoModeProvider)) {
    return Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
      ..interceptors.add(DemoInterceptor(ref.read(demoStoreProvider)));
  }

  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  final tokens = ref.read(tokenStorageProvider);

  // Shares the settings and connections, but not the interceptor below.
  // Tests swap the adapter after the provider is built, so it is copied late.
  final bare = Dio(dio.options);
  Dio plain() => bare..httpClientAdapter = dio.httpClientAdapter;

  // Which session became which, so a late 401 is retried only for the session
  // that sent it, never for the user who signed in since.
  ({String from, String to})? renewed;

  /// Trades [refresh] for a new token pair; null when that did not work.
  /// Never throws: the interceptor below would leave its caller waiting.
  Future<String?> renew(String refresh) async {
    try {
      final data = (await plain().post(ApiConstants.refresh, data: {'refreshToken': refresh})).data;
      final (access, next) = (data['accessToken'] as String, data['refreshToken'] as String);
      if (tokens.refreshToken != refresh) {
        // Signed out while waiting: nobody will use the new session, so end it.
        await plain().post(ApiConstants.logout, data: {'refreshToken': next});
        return null;
      }
      await tokens.saveTokens(accessToken: access, refreshToken: next);
      renewed = (from: refresh, to: next);
      return access;
    } catch (e) {
      // Only the server can end the session, not a lost connection.
      if (e is DioException && e.response?.statusCode == 401 && tokens.refreshToken == refresh) {
        await tokens.clear();
        if (ref.mounted) ref.read(authProvider.notifier).sessionExpired();
      }
      return null;
    }
  }

  // Requests that fail together wait for one renewal. The server reads a
  // refresh token used twice as stolen and ends every session of the user.
  ({String refresh, Future<String?> access})? renewing;
  Future<String?> renewOnce(String refresh) {
    if (renewing case final r? when r.refresh == refresh) return r.access;
    final access = renew(refresh);
    renewing = (refresh: refresh, access: access);
    return access.whenComplete(() {
      if (renewing?.refresh == refresh) renewing = null;
    });
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Signing out during a renewal: let it finish first, or the server sees
        // a renewal with a token that has just been revoked.
        if (options.path == ApiConstants.logout) await renewing?.access;
        if (options.extra[kOwnSession] == true) return handler.next(options);
        if (tokens.accessToken case final access?) {
          options.headers['Authorization'] = 'Bearer $access';
          options.extra[_sentUnder] = tokens.refreshToken;
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        final sentUnder = request.extra[_sentUnder] as String?;
        final session = tokens.refreshToken;
        if (error.response?.statusCode != 401 || sentUnder == null || session == null) {
          return handler.next(error);
        }
        final access = sentUnder == session
            ? await renewOnce(session)
            : renewed == (from: sentUnder, to: session)
                ? tokens.accessToken
                : null;
        if (access == null) return handler.next(error);
        try {
          request.headers['Authorization'] = 'Bearer $access';
          // An upload body can be read only once.
          if (request.data case final FormData form) request.data = form.clone();
          handler.resolve(await plain().fetch(request));
        } on DioException catch (e) {
          handler.next(e);
        }
      },
    ),
  );

  return dio;
});
