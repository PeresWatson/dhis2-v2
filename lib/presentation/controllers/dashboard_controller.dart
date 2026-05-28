import 'package:get/get.dart';
import 'package:dhis2_sdk/services/dashboard/dashboard_service.dart';
import 'package:dhis2_sdk/services/connectivity/connectivity_service.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class DashboardController extends GetxController {
  final DashboardService dashboardService;
  final ConnectivityService connectivityService;

  DashboardController(this.dashboardService, this.connectivityService);

  @override
  void onInit() {
    super.onInit();
    _initializeDashboards();
  }

  void _initializeDashboards() {
    AppLogger.info('Initializing dashboards');
    dashboardService.fetchDashboards();
  }

  Future<void> refreshDashboards() async {
    AppLogger.info('Refreshing dashboards');
    await dashboardService.fetchDashboards(forceRefresh: true);
  }

  void selectDashboard(int index) {
    if (index >= 0 && index < dashboardService.dashboards.length) {
      dashboardService.selectDashboard(
        dashboardService.dashboards[index],
      );
    }
  }

  List<dynamic> get dashboards => dashboardService.dashboards;
  bool get isLoading => dashboardService.isLoading;
  bool get isOnline => connectivityService.isOnline;

  RxList<dynamic> get dashboardsRx => dashboardService.dashboardsRx;
  RxBool get isLoadingRx => dashboardService.isLoadingRx;
}
