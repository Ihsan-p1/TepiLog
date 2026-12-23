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
import 'package:tepilog/shared/network_message.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

const kSessionExpired = 'Sesi berakhir. Masuk lagi untuk melanjutkan.';

// Auth state
enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;

  /// The server refused the email and password, rather than failing itself.
  final bool wrongCredentials;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.wrongCredentials = false,
  });
}

// Auth notifier
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthRepository get _authRepo => AuthRepository(ref.read(dioProvider));

  /// Goes up whenever the user picks another way in or out, so a sign-in that
  /// is still running knows that it has been overtaken.
  int _choice = 0;

  Future<void> checkAuth() async {
    if (ref.read(demoModeProvider)) {
      state = _demoState;
      return;
    }
    final tokenStorage = ref.read(tokenStorageProvider);
    if (tokenStorage.hasToken) {
      final userData = tokenStorage.userData;
      if (userData != null) {
        state = AuthState(status: AuthStatus.authenticated, user: User.fromJson(userData));
        return;
      }
    }
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> register({
    required String email,
    required String password,
    required String username,
  }) => _signIn((repo) => repo.register(email: email, password: password, username: username));

  Future<void> login({required String email, required String password}) =>
      _signIn((repo) => repo.login(email: email, password: password));

  Future<void> _signIn(Future<SignedIn> Function(AuthRepository) ask) async {
    final mine = ++_choice;
    final repo = _authRepo;
    final tokenStorage = ref.read(tokenStorageProvider);
    state = const AuthState(status: AuthStatus.loading);
    try {
      final result = await ask(repo);
      final refreshToken = result.tokens.refreshToken;
      if (mine == _choice) {
        await tokenStorage.saveTokens(
          accessToken: result.tokens.accessToken,
          refreshToken: refreshToken,
        );
      }
      if (mine == _choice) await tokenStorage.saveUserData(result.user.toJson());
      if (mine == _choice) {
        state = AuthState(status: AuthStatus.authenticated, user: result.user);
        return;
      }
      // The user went into demo meanwhile: nobody will use this session.
      if (tokenStorage.refreshToken == refreshToken) await tokenStorage.clear();
      _endOnServer(repo, refreshToken);
    } catch (e) {
      if (mine != _choice) return;
      if (e is! DioException) debugPrint('Sign-in failed (${e.runtimeType})');
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: networkMessage(e),
        wrongCredentials: e is DioException && e.response?.statusCode == 401,
      );
    }
  }

  /// Signs in as the local demo visitor; no server involved.
  ///
  /// Ends any real session first: demo can be entered from the wake screen
  /// while signed in, and leaving demo must not bring that account back.
  Future<void> enterDemo() async {
    _choice++;
    await _endSession();
    await ref.read(demoModeProvider.notifier).enter();
    state = _demoState;
  }

  static final _demoState = AuthState(
    status: AuthStatus.authenticated,
    user: User.fromJson(DemoStore.visitorJson),
  );

  Future<void> logout() async {
    _choice++;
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
    if (refresh != null) _endOnServer(repo, refresh);
  }

  static void _endOnServer(AuthRepository repo, String refreshToken) => unawaited(
    repo
        .logout(refreshToken)
        .catchError(
          (Object e) => debugPrint('Logout not confirmed by the server (${e.runtimeType})'),
        ),
  );
}

// Provider
final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
