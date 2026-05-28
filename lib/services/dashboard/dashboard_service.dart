
import 'package:get/get.dart'; // Correct syntax
import 'package:dhis2_sdk/domain/entities/dashboard.dart';
import 'package:dhis2_sdk/domain/repositories/dashboard_repository.dart';
import 'package:dhis2_sdk/services/connectivity/connectivity_service.dart';
import 'package:dhis2_sdk/core/exceptions/app_exceptions.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class DashboardService extends GetxService {
  final DashboardRepository _repository;
  final ConnectivityService _connectivityService;

  final _dashboards = <Dashboard>[].obs;
  final _selectedDashboard = Rxn<Dashboard>();
  final _isLoading = false.obs;
  final _error = Rxn<String>();

  List<Dashboard> get dashboards => _dashboards.toList();
  Dashboard? get selectedDashboard => _selectedDashboard.value;
  bool get isLoading => _isLoading.value;
  String? get error => _error.value;

  RxList<Dashboard> get dashboardsRx => _dashboards;
  Rxn<Dashboard> get selectedDashboardRx => _selectedDashboard;
  RxBool get isLoadingRx => _isLoading;
  Rxn<String> get errorRx => _error;

  DashboardService(
    this._repository,
    this._connectivityService,
  );

  Future<void> fetchDashboards({bool forceRefresh = false}) async {
    try {
      _isLoading.value = true;
      _error.value = null;

      AppLogger.info('Service: Fetching dashboards (forceRefresh: $forceRefresh)');

      final result = await _repository.getDashboards(forceRefresh: forceRefresh);

      result.map(
        onSuccess: (dashboards) {
          _dashboards.assignAll(dashboards);
          AppLogger.info('Fetched ${dashboards.length} dashboards');
        },
        onFailure: (error) {
          final errorMessage = error is AppException ? error.message : error.toString();
          _error.value = errorMessage;
          AppLogger.error('Failed to fetch dashboards', error);
        },
      );
    } catch (e) {
      _error.value = 'Unexpected error: $e';
      AppLogger.error('Unexpected error fetching dashboards', e);
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> fetchDashboardById(String id) async {
    try {
      _isLoading.value = true;
      _error.value = null;

      AppLogger.info('Service: Fetching dashboard $id');

      final result = await _repository.getDashboardById(id);

      result.map(
        onSuccess: (dashboard) {
          _selectedDashboard.value = dashboard;
          AppLogger.info('Fetched dashboard: ${dashboard.name}');
        },
        onFailure: (error) {
          final errorMessage = error is AppException ? error.message : error.toString();
          _error.value = errorMessage;
          AppLogger.error('Failed to fetch dashboard', error);
        },
      );
    } catch (e) {
      _error.value = 'Unexpected error: $e';
      AppLogger.error('Unexpected error fetching dashboard', e);
    } finally {
      _isLoading.value = false;
    }
  }

  void selectDashboard(Dashboard dashboard) {
    _selectedDashboard.value = dashboard;
  }

  void clearError() {
    _error.value = null;
  }
}
