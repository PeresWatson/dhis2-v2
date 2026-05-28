import 'dart:async';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class ConnectivityService extends GetxService {
  final _isOnline = true.obs;
  final _connectivity = Connectivity();
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;

  bool get isOnline => _isOnline.value;
  RxBool get isOnlineRx => _isOnline;

  @override
  void onInit() {
    super.onInit();
    _initConnectivity();
  }

  void _initConnectivity() {
    AppLogger.info('Initializing connectivity service');

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (result) {
        _updateConnectionStatus(result);
      },
    );

    // Check initial connection status
    _connectivity.checkConnectivity().then((result) {
      _updateConnectionStatus(result);
    });
  }

  void _updateConnectionStatus(ConnectivityResult result) {
    final wasOnline = _isOnline.value;
    _isOnline.value = result != ConnectivityResult.none;

    if (wasOnline && !_isOnline.value) {
      AppLogger.warning('Network connection lost');
      Get.rawSnackbar(
        title: 'Offline',
        message: 'No internet connection',
        duration: const Duration(seconds: 3),
      );
    } else if (!wasOnline && _isOnline.value) {
      AppLogger.info('Network connection restored');
      Get.rawSnackbar(
        title: 'Online',
        message: 'Internet connection restored',
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
