import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/app.dart';
import 'app/theme/app_theme.dart';
import 'core/controllers/app_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(AppTheme.lightStatusBarStyle);
  Get.put<AppController>(AppController(), permanent: true);
  runApp(const App());
}
