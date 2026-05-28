import 'package:get/get.dart';
import 'package:dhis2_sdk/config/api/http_client.dart';
import 'package:dhis2_sdk/config/database/database_service.dart';
import 'package:dhis2_sdk/data/datasources/dashboard_remote_datasource.dart';
import 'package:dhis2_sdk/data/datasources/dashboard_local_datasource.dart';
import 'package:dhis2_sdk/data/repositories/dashboard_repository_impl.dart';
import 'package:dhis2_sdk/domain/repositories/dashboard_repository.dart';
import 'package:dhis2_sdk/services/dashboard/dashboard_service.dart';
import 'package:dhis2_sdk/services/connectivity/connectivity_service.dart';
import 'package:dhis2_sdk/presentation/controllers/dashboard_controller.dart';

class DashboardBindings extends Bindings {
  @override
  void dependencies() {
    // Data Sources
    Get.lazyPut<DashboardRemoteDataSource>(
      () => DashboardRemoteDataSourceImpl(Get.find<HttpClient>()),
    );

    Get.lazyPut<DashboardLocalDataSource>(
      () => DashboardLocalDataSourceImpl(Get.find<DatabaseService>()),
    );

    // Repository
    Get.lazyPut<DashboardRepository>(
      () => DashboardRepositoryImpl(
        Get.find<DashboardRemoteDataSource>(),
        Get.find<DashboardLocalDataSource>(),
      ),
    );

    // Service
    Get.lazyPut(
      () => DashboardService(
        Get.find<DashboardRepository>(),
        Get.find<ConnectivityService>(),
      ),
      fenix: true,
    );

    // Controller
    Get.lazyPut(() => DashboardController(
      Get.find<DashboardService>(),
      Get.find<ConnectivityService>(),
    ));
  }
}
