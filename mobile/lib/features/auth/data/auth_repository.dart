import 'package:dio/dio.dart';
import 'package:tepilog/shared/constants/api_constants.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';
import 'package:tepilog/features/auth/domain/user.dart';
import 'package:tepilog/features/auth/domain/auth_response.dart';

typedef SignedIn = ({User user, AuthResponse tokens});

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<SignedIn> register({
    required String email,
    required String password,
    required String username,
  }) async {
    final response = await _dio.post(
      ApiConstants.register,
      data: {
        'email': email,
        'password': password,
        'username': username,
      },
      options: _ownSession,
    );

    final data = response.data as Map<String, dynamic>;

    // Backend returns: { user: {...}, accessToken, refreshToken }
    final userData = data['user'] as Map<String, dynamic>;
    return (
      user: User.fromJson(userData),
      tokens: AuthResponse.fromJson(data),
    );
  }

  Future<SignedIn> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: {
        'email': email,
        'password': password,
      },
      options: _ownSession,
    );

    final data = response.data as Map<String, dynamic>;

    // Backend returns: { user: {...}, accessToken, refreshToken }
    final userData = data['user'] as Map<String, dynamic>;
    return (
      user: User.fromJson(userData),
      tokens: AuthResponse.fromJson(data),
    );
  }

  /// Ends one session on the server. The refresh token is proof enough, so an
  /// expired access token does not get in the way.
  Future<void> logout(String refreshToken) async {
    await _dio.post(
      ApiConstants.logout,
      data: {'refreshToken': refreshToken},
      options: _ownSession,
    );
  }

  static final _ownSession = Options(extra: {kOwnSession: true});
}
