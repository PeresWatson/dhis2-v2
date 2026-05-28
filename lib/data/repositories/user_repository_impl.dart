import 'package:dhis2_sdk/data/datasources/user_remote_datasource.dart';
import 'package:dhis2_sdk/data/datasources/user_local_datasource.dart';
import 'package:dhis2_sdk/data/models/user_model.dart';
import 'package:dhis2_sdk/domain/entities/user.dart';
import 'package:dhis2_sdk/domain/repositories/user_repository.dart';
import 'package:dhis2_sdk/core/extensions/result.dart';
import 'package:dhis2_sdk/core/exceptions/app_exceptions.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;
  final UserLocalDataSource _localDataSource;

  UserRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  @override
  Future<Result<User>> login(String username, String password) async {
    try {
      AppLogger.info('Repository: Logging in user $username');

      final userModel = await _remoteDataSource.login(username, password);
      await _localDataSource.saveUser(userModel);

      return Success(userModel);
    } on AppException catch (e) {
      AppLogger.error('Login failed', e);
      return Failure(e);
    } catch (e) {
      AppLogger.error('Unexpected error during login', e);
      return Failure(
        NetworkException(
          message: 'Unexpected error: $e',
          originalException: e,
        ),
      );
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      AppLogger.info('Repository: Logging out user');

      await _remoteDataSource.logout();
      await _localDataSource.deleteUser();

      return Success(null);
    } on AppException catch (e) {
      AppLogger.error('Logout failed', e);
      return Failure(e);
    }
  }

  @override
  Future<Result<User?>> getAuthenticatedUser() async {
    try {
      final user = await _localDataSource.getUser();
      return Success(user);
    } on AppException catch (e) {
      return Failure(e);
    }
  }

  @override
  Future<Result<void>> saveUserLocally(User user) async {
    try {
      final userModel = UserModel(
        id: user.id,
        username: user.username,
        email: user.email,
        firstName: user.firstName,
        lastName: user.lastName,
        token: user.token,
        isLoggedIn: user.isLoggedIn,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
      );

      await _localDataSource.saveUser(userModel);
      return Success(null);
    } on AppException catch (e) {
      return Failure(e);
    }
  }
}
