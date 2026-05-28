import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dhis2_sdk/services/auth/auth_service.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class LoginController extends GetxController {
  final AuthService authService;

  late TextEditingController usernameController;
  late TextEditingController passwordController;

  final _isPasswordVisible = false.obs;
  final _rememberMe = false.obs;

  bool get isPasswordVisible => _isPasswordVisible.value;
  bool get rememberMe => _rememberMe.value;

  LoginController(this.authService);

  @override
  void onInit() {
    super.onInit();
    usernameController = TextEditingController();
    passwordController = TextEditingController();
  }

  void togglePasswordVisibility() {
    _isPasswordVisible.value = !_isPasswordVisible.value;
  }

  void toggleRememberMe() {
    _rememberMe.value = !_rememberMe.value;
    authService.setRememberMe(_rememberMe.value);
  }

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      Get.rawSnackbar(
        title: 'Validation Error',
        message: 'Please enter username and password',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    AppLogger.info('Login attempt for user: $username');

    final success = await authService.login(username, password);

    if (success) {
      Get.offAllNamed('/home');
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
