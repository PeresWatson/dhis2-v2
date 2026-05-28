import 'package:get/get.dart';
import 'package:dhis2_sdk/config/database/database_service.dart';
import 'package:dhis2_sdk/config/storage/secure_storage_service.dart';
import 'package:dhis2_sdk/config/api/http_client.dart';

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    // Core Services
    Get.lazyPut(() => DatabaseService());
    Get.lazyPut(() => SecureStorageService());
    Get.lazyPut(() => HttpClient());
  }
}