import 'package:get/get.dart';
import 'package:dhis2_sdk/services/auth/auth_service.dart';
import 'package:dhis2_sdk/services/sync/sync_service.dart';
import 'package:dhis2_sdk/services/connectivity/connectivity_service.dart';
import 'package:dhis2_sdk/services/dashboard/dashboard_service.dart';
import 'package:dhis2_sdk/presentation/controllers/home_controller.dart';

class HomeBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => SyncService(
        Get.find<ConnectivityService>(),
        Get.find<DashboardService>(),
      ),
      fenix: true,
    );

    Get.lazyPut(() => HomeController(
      Get.find<AuthService>(),
      Get.find<SyncService>(),
    ));
  }
}
