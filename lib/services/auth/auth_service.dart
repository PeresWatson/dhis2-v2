import 'package:get/get.dart';
import 'package:dhis2_sdk/domain/entities/user.dart';
import 'package:dhis2_sdk/domain/repositories/user_repository.dart';
import 'package:dhis2_sdk/core/extensions/result.dart';
import 'package:dhis2_sdk/core/exceptions/app_exceptions.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class AuthService extends GetxService {
  final UserRepository _userRepository;

  final _currentUser = Rxn<User>();
  final _isLoading = false.obs;
  final _isAuthenticated = false.obs;
  final _rememberMe = false.obs;

  User? get currentUser => _currentUser.value;
  bool get isAuthenticated => _isAuthenticated.value;
  bool get isLoading => _isLoading.value;

  Rxn<User> get currentUserRx => _currentUser;
  RxBool get isAuthenticatedRx => _isAuthenticated;
  RxBool get isLoadingRx => _isLoading;

  AuthService(this._userRepository);

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      AppLogger.info('Initializing authentication');

      final result = await _userRepository.getAuthenticatedUser();

      result.map(
        onSuccess: (user) {
          if (user != null) {
            _currentUser.value = user;
            _isAuthenticated.value = true;
            AppLogger.info('User restored from local storage');
          }
        },
        onFailure: (error) {
          AppLogger.warning('Failed to restore user session: $error');
        },
      );
    } catch (e) {
      AppLogger.error('Error during auth initialization', e);
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      _isLoading.value = true;
      AppLogger.info('Attempting login for: $username');

      final result = await _userRepository.login(username, password);

      bool success = false;
      result.map(
        onSuccess: (user) {
          _currentUser.value = user;
          _isAuthenticated.value = true;
          success = true;
          AppLogger.info('Login successful for: ${user.username}');

          Get.rawSnackbar(
            title: 'Success',
            message: 'Login successful',
            duration: const Duration(seconds: 2),
          );
        },
        onFailure: (error) {
          AppLogger.error('Login failed', error);
          final errorMessage = error is AppException ? error.message : error.toString();
          Get.rawSnackbar(
            title: 'Error',
            message: errorMessage,
            duration: const Duration(seconds: 3),
          );
        },
      );

      return success;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> logout() async {
    try {
      _isLoading.value = true;
      AppLogger.info('Attempting logout');

      final result = await _userRepository.logout();

      bool success = false;
      result.map(
        onSuccess: (value) {
          _currentUser.value = null;
          _isAuthenticated.value = false;
          _rememberMe.value = false;
          success = true;
          AppLogger.info('Logout successful');

          Get.rawSnackbar(
            title: 'Success',
            message: 'Logged out successfully',
            duration: const Duration(seconds: 2),
          );
        },
        onFailure: (error) {
          AppLogger.error('Logout failed', error);
        },
      );

      return success;
    } finally {
      _isLoading.value = false;
    }
  }

  void setRememberMe(bool value) {
    _rememberMe.value = value;
  }
}
