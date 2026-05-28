import 'package:get/get.dart';
import 'package:dhis2_sdk/config/api/http_client.dart';
import 'package:dhis2_sdk/config/database/database_service.dart';
import 'package:dhis2_sdk/config/storage/secure_storage_service.dart';
import 'package:dhis2_sdk/data/datasources/user_remote_datasource.dart';
import 'package:dhis2_sdk/data/datasources/user_local_datasource.dart';
import 'package:dhis2_sdk/data/repositories/user_repository_impl.dart';
import 'package:dhis2_sdk/domain/repositories/user_repository.dart';
import 'package:dhis2_sdk/services/auth/auth_service.dart';
import 'package:dhis2_sdk/presentation/controllers/login_controller.dart';

class AuthBindings extends Bindings {
  @override
  void dependencies() {
    // Data Sources
    Get.lazyPut<UserRemoteDataSource>(
      () => UserRemoteDataSourceImpl(Get.find<HttpClient>()),
    );

    Get.lazyPut<UserLocalDataSource>(
      () => UserLocalDataSourceImpl(
        Get.find<DatabaseService>(),
        Get.find<SecureStorageService>(),
      ),
    );

    // Repository
    Get.lazyPut<UserRepository>(
      () => UserRepositoryImpl(
        Get.find<UserRemoteDataSource>(),
        Get.find<UserLocalDataSource>(),
      ),
    );

    // Service
    Get.lazyPut(
      () => AuthService(Get.find<UserRepository>()),
      fenix: true,
    );

    // Controller
    Get.lazyPut(() => LoginController(Get.find<AuthService>()));
  }
}
