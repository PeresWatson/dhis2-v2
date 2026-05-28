import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dhis2_sdk/config/bindings/initial_bindings.dart';
import 'package:dhis2_sdk/config/bindings/auth_bindings.dart';
import 'package:dhis2_sdk/config/bindings/dashboard_bindings.dart';
import 'package:dhis2_sdk/config/bindings/home_bindings.dart';
import 'package:dhis2_sdk/presentation/pages/login_page.dart';
import 'package:dhis2_sdk/presentation/pages/home_page.dart';
import 'package:dhis2_sdk/presentation/pages/dashboard_detail_page.dart';
import 'package:dhis2_sdk/services/auth/auth_service.dart';

abstract class AppRoutes {
  static const String login = '/login';
  static const String home = '/home';
  static const String dashboardDetail = '/dashboard-detail';
}

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      bindings: [
        InitialBindings(),
        AuthBindings(),
      ],
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      bindings: [
        DashboardBindings(),
        HomeBindings(),
      ],
      middlewares: [
        AuthMiddleware(),
      ],
    ),
    GetPage(
      name: AppRoutes.dashboardDetail,
      page: () => const DashboardDetailPage(),
      binding: DashboardBindings(),
    ),
  ];
}

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<AuthService?>();
    
    if (authService == null || !authService.isAuthenticated) {
      return RouteSettings(name: AppRoutes.login);
    }
    
    return null;
  }
}
