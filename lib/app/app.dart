import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import 'bindings/initial_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

class BandPathApp extends StatelessWidget {
  const BandPathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      initialRoute: kIsWeb ? AppRoutes.adminDashboard : AppRoutes.splash,
      getPages: AppPages.pages,
      theme: AppTheme.light(),
    );
  }
}
