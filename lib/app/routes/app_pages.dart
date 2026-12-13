// lib/app/routes/app_pages.dart

import 'package:get/get.dart';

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
  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.initial,
      page: () {
        if (ApiConstants.configured) {
          return const DashboardPage();
        }
        return const LoginPage();
      },
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardPage(),
    ),
    GetPage(
      name: AppRoutes.rooms,
      page: () => const ManajemenKamarPage(showBackButton: true),
    ),
    GetPage(
      name: AppRoutes.roomDetail,
      page: () => const DetailKamarPage(),
    ),
    GetPage(
      name: AppRoutes.tenants,
      page: () => const ManajemenPenghuniPage(showBackButton: true),
    ),
    GetPage(
      name: AppRoutes.finance,
      page: () => const KeuanganPage(showBackButton: true),
    ),
  ];
}
