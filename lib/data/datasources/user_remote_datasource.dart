import 'package:dhis2_sdk/config/api/http_client.dart';
import 'package:dhis2_sdk/data/models/user_model.dart';
import 'package:dhis2_sdk/core/exceptions/app_exceptions.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';
import 'package:dio/dio.dart';

abstract class UserRemoteDataSource {
  Future<UserModel> login(String username, String password);
  Future<void> logout();
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final HttpClient _httpClient;

  UserRemoteDataSourceImpl(this._httpClient);

  @override
  Future<UserModel> login(String username, String password) async {
    try {
      AppLogger.info('Attempting login for user: $username');

      // For demo purposes, we'll use basic auth
      final String credentials = '$username:$password';
      final String encoded = _encodeBase64(credentials);

      final response = await _httpClient.get(
        '/api/me',
      );

      if (response.isEmpty) {
        throw AuthenticationException(
          message: 'Invalid credentials',
          code: 'INVALID_CREDENTIALS',
        );
      }

      // Create user model from response
      final userModel = UserModel(
        id: response['id'] ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
        username: response['username'] ?? username,
        email: response['email'],
        firstName: response['firstName'],
        lastName: response['lastName'],
        token: encoded,
        isLoggedIn: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      AppLogger.info('Login successful for user: ${userModel.username}');
      return userModel;
    } on DioException catch (e) {
      AppLogger.error('Network error during login', e);
      throw NetworkException(
        message: 'Network error: ${e.message}',
        code: 'NETWORK_ERROR',
        originalException: e,
      );
    } catch (e) {
      AppLogger.error('Login failed', e);
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      AppLogger.info('Logging out user');
      // DHIS2 doesn't have a specific logout endpoint, but we clear auth
      _httpClient.clearAuthToken();
    } catch (e) {
      AppLogger.error('Logout failed', e);
      rethrow;
    }
  }

  String _encodeBase64(String input) {
    return Uri.encodeFull(input);
  }
}