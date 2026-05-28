import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dhis2_sdk/presentation/controllers/dashboard_controller.dart';
import 'package:dhis2_sdk/services/dashboard/dashboard_service.dart';

class DashboardDetailPage extends GetView<DashboardController> {
  const DashboardDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dashboardService = Get.find<DashboardService>();

    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            dashboardService.selectedDashboard?.name ?? 'Dashboard',
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(
        () {
          final dashboard = dashboardService.selectedDashboard;

          if (dashboard == null) {
            return const Center(
              child: Text('No dashboard selected'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dashboard.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (dashboard.description != null)
                  Text(
                    dashboard.description!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Dashboard Info',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow('ID', dashboard.id),
                        _buildInfoRow(
                          'Last Synced',
                          dashboard.lastSync?.toLocal().toString() ?? 'Never',
                        ),
                        _buildInfoRow(
                          'Created',
                          dashboard.createdAt.toLocal().toString(),
                        ),
                        _buildInfoRow(
                          'Status',
                          dashboard.isStale ? 'Stale' : 'Fresh',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
