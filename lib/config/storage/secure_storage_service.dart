import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class SecureStorageService {
  static const String _serviceName = 'dhis2_sdk_storage';

  final _storage = const FlutterSecureStorage();

  Future<void> write({
    required String key,
    required String value,
  }) async {
    try {
      await _storage.write(
        key: key,
        value: value,
      );
      AppLogger.debug('Stored value for key: $key');
    } catch (e) {
      AppLogger.error('Error storing secure value', e);
      rethrow;
    }
  }

  Future<String?> read({required String key}) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      AppLogger.error('Error reading secure value', e);
      return null;
    }
  }

  Future<void> delete({required String key}) async {
    try {
      await _storage.delete(key: key);
      AppLogger.debug('Deleted secure value for key: $key');
    } catch (e) {
      AppLogger.error('Error deleting secure value', e);
      rethrow;
    }
  }

  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
      AppLogger.info('Cleared all secure storage');
    } catch (e) {
      AppLogger.error('Error clearing secure storage', e);
      rethrow;
    }
  }
}
