import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dhis2_sdk/presentation/controllers/home_controller.dart';
import 'package:dhis2_sdk/presentation/controllers/dashboard_controller.dart';
import 'package:dhis2_sdk/services/sync/sync_service.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dashboardController = Get.find<DashboardController>();
    final syncService = Get.find<SyncService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboards'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: dashboardController.refreshDashboards,
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: controller.performManualSync,
                child: const Text('Sync Now'),
              ),
              PopupMenuItem(
                onTap: controller.logout,
                child: const Text('Logout'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.userGreeting,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Row(
                    children: [
                      Icon(
                        syncService.isSyncing
                            ? Icons.cloud_upload
                            : Icons.cloud_done,
                        color: syncService.isSyncing ? Colors.orange : Colors.green,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        syncService.isSyncing
                            ? 'Syncing...'
                            : syncService.lastSyncTime != null
                                ? 'Last synced: ${syncService.lastSyncTime!.toLocal()}'
                                : 'Not synced yet',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Dashboards List
          Expanded(
            child: Obx(
              () {
                if (dashboardController.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (dashboardController.dashboards.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.dashboard,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text('No dashboards available'),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: dashboardController.refreshDashboards,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: dashboardController.dashboards.length,
                  itemBuilder: (context, index) {
                    final dashboard = dashboardController.dashboards[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.dashboard),
                        title: Text(dashboard.name),
                        subtitle: Text(dashboard.description ?? 'No description'),
                        trailing: const Icon(Icons.arrow_forward),
                        onTap: () {
                          dashboardController.selectDashboard(index);
                          Get.toNamed('/dashboard-detail');
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Offline indicator
          Obx(
            () => !dashboardController.isOnline
                ? Container(
                    color: Colors.red.shade100,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          color: Colors.red,
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'You are offline - viewing cached data',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
