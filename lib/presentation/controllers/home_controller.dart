import 'package:get/get.dart';
import 'package:dhis2_sdk/services/auth/auth_service.dart';
import 'package:dhis2_sdk/services/sync/sync_service.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class HomeController extends GetxController {
  final AuthService _authService;
  final SyncService _syncService;

  String get userGreeting {
    final user = _authService.currentUser;
    if (user != null) {
      final firstName = user.firstName ?? 'User';
      return 'Hello, $firstName!';
    }
    return 'Welcome!';
  }

  bool get isAuthenticated => _authService.isAuthenticated;

  Future<void> performManualSync() async {
    AppLogger.info('Manual sync requested');
    await _syncService.performSync();
  }

  Future<void> logout() async {
    AppLogger.info('Logout requested');
    final success = await _authService.logout();

    if (success) {
      Get.offAllNamed('/login');
    }
  }

  HomeController(this._authService, this._syncService);
}