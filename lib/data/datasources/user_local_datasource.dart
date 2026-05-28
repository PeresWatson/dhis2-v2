import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:dhis2_sdk/config/database/database_service.dart';
import 'package:dhis2_sdk/config/storage/secure_storage_service.dart';
import 'package:dhis2_sdk/core/constants/app_constants.dart';
import 'package:dhis2_sdk/data/models/user_model.dart';
import 'package:dhis2_sdk/core/exceptions/app_exceptions.dart' as app_exceptions;
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

abstract class UserLocalDataSource {
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getUser();
  Future<void> deleteUser();
  Future<void> saveToken(String token);
  Future<String?> getToken();
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  final DatabaseService _databaseService;
  final SecureStorageService _secureStorage;

  UserLocalDataSourceImpl(
    this._databaseService,
    this._secureStorage,
  );

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      final db = await _databaseService.database;

      // Save to database
      await db.insert(
        'users',
        user.toDatabase(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Save token to secure storage
      await _secureStorage.write(
        key: AppConstants.userTokenKey,
        value: user.token,
      );

      AppLogger.info('User saved locally: ${user.username}');
    } catch (e) {
      AppLogger.error('Error saving user', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to save user',
        originalException: e,
      );
    }
  }

  @override
  Future<UserModel?> getUser() async {
    try {
      final db = await _databaseService.database;

      final result = await db.query(
        'users',
        where: 'isLoggedIn = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (result.isEmpty) {
        return null;
      }

      return UserModel.fromDatabase(result.first);
    } catch (e) {
      AppLogger.error('Error retrieving user', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to retrieve user',
        originalException: e,
      );
    }
  }

  @override
  Future<void> deleteUser() async {
    try {
      final db = await _databaseService.database;

      await db.delete(
        'users',
        where: 'isLoggedIn = ?',
        whereArgs: [1],
      );

      await _secureStorage.delete(key: AppConstants.userTokenKey);

      AppLogger.info('User deleted locally');
    } catch (e) {
      AppLogger.error('Error deleting user', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to delete user',
        originalException: e,
      );
    }
  }

  @override
  Future<void> saveToken(String token) async {
    try {
      await _secureStorage.write(
        key: AppConstants.userTokenKey,
        value: token,
      );
      AppLogger.debug('Token saved securely');
    } catch (e) {
      AppLogger.error('Error saving token', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to save token',
        originalException: e,
      );
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return await _secureStorage.read(key: AppConstants.userTokenKey);
    } catch (e) {
      AppLogger.error('Error retrieving token', e);
      return null;
    }
  }
}
