import 'package:dhis2_sdk/domain/entities/user.dart';
import 'package:dhis2_sdk/core/extensions/result.dart';

abstract class UserRepository {
  Future<Result<User>> login(String username, String password);
  Future<Result<void>> logout();
  Future<Result<User?>> getAuthenticatedUser();
  Future<Result<void>> saveUserLocally(User user);
}