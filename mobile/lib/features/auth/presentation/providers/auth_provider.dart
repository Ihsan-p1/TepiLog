import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/auth/data/auth_repository.dart';
import 'package:tepilog/features/auth/domain/user.dart';
import 'package:tepilog/features/demo/data/demo_store.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/post/presentation/providers/upload_provider.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

const kSessionExpired = 'Sesi berakhir. Masuk lagi untuk melanjutkan.';

// Auth state
enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
  });

  AuthState copyWith({AuthStatus? status, User? user, String? error}) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
    );
  }
}

// Auth notifier
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthRepository get _authRepo => AuthRepository(ref.read(dioProvider));

  Future<void> checkAuth() async {
    if (ref.read(demoModeProvider)) {
      state = _demoState;
      return;
    }
    final tokenStorage = ref.read(tokenStorageProvider);
    if (tokenStorage.hasToken) {
      final userData = tokenStorage.userData;
      if (userData != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: User.fromJson(userData),
        );
        return;
      }
    }
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> register({
    required String email,
    required String password,
    required String username,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final result = await _authRepo.register(
        email: email,
        password: password,
        username: username,
      );
      // The user went into demo while this request was in flight.
      if (ref.read(demoModeProvider)) return;
      final tokenStorage = ref.read(tokenStorageProvider);
      await tokenStorage.saveTokens(
        accessToken: result.tokens.accessToken,
        refreshToken: result.tokens.refreshToken,
      );
      await tokenStorage.saveUserData(result.user.toJson());
      state = AuthState(
        status: AuthStatus.authenticated,
        user: result.user,
      );
    } on DioException catch (e) {
      if (ref.read(demoModeProvider)) return;
      final message =
          e.response?.data?['error'] as String? ?? 'Registrasi gagal';
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: message,
      );
    } catch (e) {
      if (ref.read(demoModeProvider)) return;
      debugPrint('Register error: $e');
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        error: 'Terjadi kesalahan, coba lagi',
      );
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final result = await _authRepo.login(
        email: email,
        password: password,
      );
      // The user went into demo while this request was in flight.
      if (ref.read(demoModeProvider)) return;
      final tokenStorage = ref.read(tokenStorageProvider);
      await tokenStorage.saveTokens(
        accessToken: result.tokens.accessToken,
        refreshToken: result.tokens.refreshToken,
      );
      await tokenStorage.saveUserData(result.user.toJson());
      state = AuthState(
        status: AuthStatus.authenticated,
        user: result.user,
      );
    } on DioException catch (e) {
      if (ref.read(demoModeProvider)) return;
      final message =
          e.response?.data?['error'] as String? ?? 'Login gagal';
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: message,
      );
    } catch (e) {
      if (ref.read(demoModeProvider)) return;
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        error: 'Terjadi kesalahan, coba lagi',
      );
    }
  }

  /// Signs in as the local demo visitor; no server involved.
  ///
  /// Ends any real session first: demo can be entered from the wake screen
  /// while signed in, and leaving demo must not bring that account back.
  Future<void> enterDemo() async {
    await _endSession();
    await ref.read(demoModeProvider.notifier).enter();
    state = _demoState;
  }

  static final _demoState = AuthState(
    status: AuthStatus.authenticated,
    user: User.fromJson(DemoStore.visitorJson),
  );

  Future<void> logout() async {
    if (ref.read(demoModeProvider)) {
      // First, or Saya asks the real server for this user's photos.
      state = const AuthState(status: AuthStatus.unauthenticated);
      await ref.read(demoModeProvider.notifier).exit();
      _forgetUser();
      return;
    }
    await _endSession();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// The server refused to renew the session: it ran out, or was ended from
  /// another device.
  void sessionExpired() {
    _forgetUser();
    state = const AuthState(status: AuthStatus.unauthenticated, error: kSessionExpired);
  }

  /// What the next person on this phone must not find: the photo picked for
  /// upload and the area of the map.
  void _forgetUser() {
    ref.invalidate(uploadProvider);
    ref.invalidate(mapProvider);
  }

  /// Forgets the tokens at once, then tells the server in the background, so
  /// signing out never waits for the network.
  /// ponytail: offline, the server keeps the session until its refresh token
  /// expires; a retry queue would have to keep that token on the phone.
  Future<void> _endSession() async {
    final tokens = ref.read(tokenStorageProvider);
    final refresh = tokens.refreshToken;
    final repo = _authRepo;
    await tokens.clear();
    _forgetUser();
    if (refresh == null) return;
    unawaited(repo.logout(refresh).catchError(
        (Object e) => debugPrint('Logout not confirmed by the server (${e.runtimeType})')));
  }
}

// Provider
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
