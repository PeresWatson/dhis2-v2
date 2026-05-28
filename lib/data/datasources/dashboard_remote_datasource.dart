import 'package:dhis2_sdk/config/api/http_client.dart';
import 'package:dhis2_sdk/data/models/dashboard_model.dart';
import 'package:dhis2_sdk/core/exceptions/app_exceptions.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';
import 'package:dio/dio.dart';

abstract class DashboardRemoteDataSource {
  Future<List<DashboardModel>> fetchDashboards();
  Future<DashboardModel> fetchDashboardById(String id);
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final HttpClient _httpClient;

  DashboardRemoteDataSourceImpl(this._httpClient);

  @override
  Future<List<DashboardModel>> fetchDashboards() async {
    try {
      AppLogger.info('Fetching dashboards from API');

      final response = await _httpClient.get(
        '/api/dashboards?fields=:all&paging=false',
      );

      final dashboards = response['dashboards'] as List? ?? [];

      return dashboards
          .map((dash) => DashboardModel.fromJson({
            ...dash,
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': DateTime.now().toIso8601String(),
            'isStale': false,
          }))
          .toList();
    } on DioException catch (e) {
      AppLogger.error('Network error fetching dashboards', e);
      throw NetworkException(
        message: 'Failed to fetch dashboards: ${e.message}',
        code: 'NETWORK_ERROR',
        originalException: e,
      );
    } catch (e) {
      AppLogger.error('Error fetching dashboards', e);
      rethrow;
    }
  }

  @override
  Future<DashboardModel> fetchDashboardById(String id) async {
    try {
      AppLogger.info('Fetching dashboard: $id');

      final response = await _httpClient.get(
        '/api/dashboards/$id?fields=:all',
      );

      return DashboardModel.fromJson({
        ...response,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'isStale': false,
      });
    } on DioException catch (e) {
      AppLogger.error('Network error fetching dashboard', e);
      throw NetworkException(
        message: 'Failed to fetch dashboard: ${e.message}',
        code: 'NETWORK_ERROR',
        originalException: e,
      );
    } catch (e) {
      AppLogger.error('Error fetching dashboard', e);
      rethrow;
    }
  }
}