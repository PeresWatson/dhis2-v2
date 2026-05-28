import 'package:dhis2_sdk/data/datasources/dashboard_remote_datasource.dart';
import 'package:dhis2_sdk/data/datasources/dashboard_local_datasource.dart';
import 'package:dhis2_sdk/data/models/dashboard_model.dart';
import 'package:dhis2_sdk/domain/entities/dashboard.dart';
import 'package:dhis2_sdk/domain/repositories/dashboard_repository.dart';
import 'package:dhis2_sdk/core/extensions/result.dart';
import 'package:dhis2_sdk/core/exceptions/app_exceptions.dart';
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;
  final DashboardLocalDataSource _localDataSource;

  DashboardRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  @override
  Future<Result<List<Dashboard>>> getDashboards({
    bool forceRefresh = false,
  }) async {
    try {
      AppLogger.info('Repository: Fetching dashboards (forceRefresh: $forceRefresh)');

      // Offline-first: Try local cache first
      if (!forceRefresh) {
        final cachedDashboards = await _localDataSource.getAllDashboards();
        if (cachedDashboards.isNotEmpty) {
          AppLogger.info('Returning cached dashboards: ${cachedDashboards.length}');
          return Success(cachedDashboards);
        }
      }

      // Fetch from remote if no cache or force refresh
      final remoteDashboards = await _remoteDataSource.fetchDashboards();

      // Save to local cache
      await _localDataSource.saveDashboards(remoteDashboards);

      return Success(remoteDashboards);
    } on AppException catch (e) {
      AppLogger.error('Failed to fetch dashboards', e);
      
      // Try to return cached data as fallback
      try {
        final cachedDashboards = await _localDataSource.getAllDashboards();
        if (cachedDashboards.isNotEmpty) {
          AppLogger.warning('Returning stale cached dashboards due to error');
          return Success(cachedDashboards);
        }
      } catch (_) {}

      return Failure(e);
    } catch (e) {
      AppLogger.error('Unexpected error fetching dashboards', e);
      return Failure(
        NetworkException(
          message: 'Unexpected error: $e',
          originalException: e,
        ),
      );
    }
  }

  @override
  Future<Result<Dashboard>> getDashboardById(
    String id, {
    bool forceRefresh = false,
  }) async {
    try {
      AppLogger.info('Repository: Fetching dashboard $id (forceRefresh: $forceRefresh)');

      // Try local cache first
      if (!forceRefresh) {
        final cached = await _localDataSource.getDashboardById(id);
        if (cached != null) {
          AppLogger.info('Returning cached dashboard: $id');
          return Success(cached);
        }
      }

      // Fetch from remote
      final remote = await _remoteDataSource.fetchDashboardById(id);

      // Save to local cache
      await _localDataSource.updateDashboard(remote);

      return Success(remote);
    } on AppException catch (e) {
      AppLogger.error('Failed to fetch dashboard', e);

      // Try stale cache as fallback
      try {
        final cached = await _localDataSource.getDashboardById(id);
        if (cached != null) {
          AppLogger.warning('Returning stale cached dashboard');
          return Success(cached);
        }
      } catch (_) {}

      return Failure(e);
    }
  }
}
