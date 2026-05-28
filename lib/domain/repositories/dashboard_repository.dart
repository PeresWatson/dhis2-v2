import 'package:dhis2_sdk/domain/entities/dashboard.dart';
import 'package:dhis2_sdk/core/extensions/result.dart';

abstract class DashboardRepository {
  Future<Result<List<Dashboard>>> getDashboards({bool forceRefresh = false});
  Future<Result<Dashboard>> getDashboardById(String id, {bool forceRefresh = false});
}