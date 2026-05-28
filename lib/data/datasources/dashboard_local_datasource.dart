import 'package:sqflite/sqflite.dart';
import 'package:dhis2_sdk/config/database/database_service.dart';
import 'package:dhis2_sdk/data/models/dashboard_model.dart';
import 'package:dhis2_sdk/core/exceptions/app_exceptions.dart' as app_exceptions;
import 'package:dhis2_sdk/utils/logger/app_logger.dart';

abstract class DashboardLocalDataSource {
  Future<void> saveDashboards(List<DashboardModel> dashboards);
  Future<List<DashboardModel>> getAllDashboards();
  Future<DashboardModel?> getDashboardById(String id);
  Future<void> updateDashboard(DashboardModel dashboard);
  Future<void> deleteDashboard(String id);
}

class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  final DatabaseService _databaseService;

  DashboardLocalDataSourceImpl(this._databaseService);

  @override
  Future<void> saveDashboards(List<DashboardModel> dashboards) async {
    try {
      final db = await _databaseService.database;

      for (final dashboard in dashboards) {
        await db.insert(
          'dashboards',
          dashboard.toDatabase(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      AppLogger.info('Saved ${dashboards.length} dashboards locally');
    } catch (e) {
      AppLogger.error('Error saving dashboards', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to save dashboards',
        originalException: e,
      );
    }
  }

  @override
  Future<List<DashboardModel>> getAllDashboards() async {
    try {
      final db = await _databaseService.database;

      final results = await db.query('dashboards');

      return results
          .map((dash) => DashboardModel.fromDatabase(dash))
          .toList();
    } catch (e) {
      AppLogger.error('Error retrieving dashboards', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to retrieve dashboards',
        originalException: e,
      );
    }
  }

  @override
  Future<DashboardModel?> getDashboardById(String id) async {
    try {
      final db = await _databaseService.database;

      final results = await db.query(
        'dashboards',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (results.isEmpty) {
        return null;
      }

      return DashboardModel.fromDatabase(results.first);
    } catch (e) {
      AppLogger.error('Error retrieving dashboard', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to retrieve dashboard',
        originalException: e,
      );
    }
  }

  @override
  Future<void> updateDashboard(DashboardModel dashboard) async {
    try {
      final db = await _databaseService.database;

      await db.update(
        'dashboards',
        dashboard.toDatabase(),
        where: 'id = ?',
        whereArgs: [dashboard.id],
      );

      AppLogger.info('Dashboard updated: ${dashboard.id}');
    } catch (e) {
      AppLogger.error('Error updating dashboard', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to update dashboard',
        originalException: e,
      );
    }
  }

  @override
  Future<void> deleteDashboard(String id) async {
    try {
      final db = await _databaseService.database;

      await db.delete(
        'dashboards',
        where: 'id = ?',
        whereArgs: [id],
      );

      AppLogger.info('Dashboard deleted: $id');
    } catch (e) {
      AppLogger.error('Error deleting dashboard', e);
      throw app_exceptions.DatabaseException(
        message: 'Failed to delete dashboard',
        originalException: e,
      );
    }
  }
}
