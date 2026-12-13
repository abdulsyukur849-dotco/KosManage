import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../core/controllers/app_controller.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'KosManage App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.initial,
      getPages: AppPages.pages,
      initialBinding: BindingsBuilder(() {
        if (!Get.isRegistered<AppController>()) {
          Get.put<AppController>(AppController(), permanent: true);
        }
      }),
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.lightStatusBarStyle,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
