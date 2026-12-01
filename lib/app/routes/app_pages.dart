// lib/app/routes/app_pages.dart

import 'package:flutter/material.dart';

import '../../core/constants/api_constants.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/register_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/payments/pages/keuangan_page.dart';
import '../../features/rooms/pages/detail_kamar_page.dart';
import '../../features/rooms/pages/manajemen_kamar_page.dart';
import '../../features/tenants/pages/manajemen_penghuni_page.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final Map<String, WidgetBuilder> routes = {
    AppRoutes.initial: (context) {
      if (ApiConstants.configured) {
        return const DashboardPage();
      }
      return const LoginPage();
    },
    AppRoutes.login: (context) => const LoginPage(),
    AppRoutes.register: (context) => const RegisterPage(),
    AppRoutes.dashboard: (context) => const DashboardPage(),
    AppRoutes.rooms: (context) => const ManajemenKamarPage(
          showBackButton: true,
        ),
    AppRoutes.roomDetail: (context) => const DetailKamarPage(),
    AppRoutes.tenants: (context) => const ManajemenPenghuniPage(
          showBackButton: true,
        ),
    AppRoutes.finance: (context) => const KeuanganPage(
          showBackButton: true,
        ),
  };
}
