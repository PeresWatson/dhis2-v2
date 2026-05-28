import 'dart:async';
import 'package:get/get.dart';
import 'package:dhis2_sdk/services/connectivity/connectivity_service.dart';
import 'package:dhis2_sdk/services/dashboard/dashboard_service.dart';
import 'package:dhis2_sdk/core/constants/app_constants.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class SyncService extends GetxService {
  final ConnectivityService _connectivityService;
  final DashboardService _dashboardService;

  final _isSyncing = false.obs;
  final _lastSyncTime = Rxn<DateTime>();
  final _syncProgress = 0.0.obs;
  final _pendingSyncCount = 0.obs;

  bool get isSyncing => _isSyncing.value;
  DateTime? get lastSyncTime => _lastSyncTime.value;
  double get syncProgress => _syncProgress.value;
  int get pendingSyncCount => _pendingSyncCount.value;

  RxBool get isSyncingRx => _isSyncing;
  Rxn<DateTime> get lastSyncTimeRx => _lastSyncTime;
  RxDouble get syncProgressRx => _syncProgress;
  RxInt get pendingSyncCountRx => _pendingSyncCount;

  Timer? _syncTimer;

  SyncService(
    this._connectivityService,
    this._dashboardService,
  );

  @override
  void onInit() {
    super.onInit();
    _initializeSync();
  }

  void _initializeSync() {
    AppLogger.info('Initializing sync service');

    // Listen to connectivity changes
    ever(_connectivityService.isOnlineRx, (_) {
      if (_connectivityService.isOnline) {
        AppLogger.info('Connection restored, attempting sync');
        performSync();
      }
    });

    // Start periodic sync
    _startPeriodicSync();
  }

  void _startPeriodicSync() {
    _syncTimer?.cancel();

    _syncTimer = Timer.periodic(
      AppConstants.syncInterval,
      (_) {
        if (_connectivityService.isOnline && !_isSyncing.value) {
          performSync();
        }
      },
    );

    AppLogger.info('Periodic sync started (interval: ${AppConstants.syncInterval})');
  }

  Future<void> performSync() async {
    if (_isSyncing.value) {
      AppLogger.warning('Sync already in progress');
      return;
    }

    try {
      _isSyncing.value = true;
      _syncProgress.value = 0.0;

      AppLogger.info('Starting synchronization');

      // Sync dashboards
      await _syncDashboards();

      _lastSyncTime.value = DateTime.now();
      _syncProgress.value = 1.0;

      AppLogger.info('Synchronization completed successfully');

      Get.rawSnackbar(
        title: 'Sync Complete',
        message: 'Data synchronized successfully',
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      AppLogger.error('Sync failed', e);

      Get.rawSnackbar(
        title: 'Sync Failed',
        message: 'Unable to sync data: $e',
        duration: const Duration(seconds: 3),
      );
    } finally {
      _isSyncing.value = false;
    }
  }

  Future<void> _syncDashboards() async {
    try {
      _syncProgress.value = 0.25;
      await _dashboardService.fetchDashboards(forceRefresh: true);
      _syncProgress.value = 1.0;
    } catch (e) {
      AppLogger.error('Dashboard sync failed', e);
      rethrow;
    }
  }

  @override
  void onClose() {
    _syncTimer?.cancel();
    super.onClose();
  }
}
