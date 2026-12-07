import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/app/bindings/initial_binding.dart';
import 'package:campusride/app/routes/app_pages.dart';
import 'package:campusride/core/constants/app_strings.dart';
import 'package:campusride/core/theme/app_theme.dart';

/// Root application widget.
class CampusRideApp extends StatelessWidget {
  const CampusRideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      defaultTransition: Transition.cupertino,
      initialBinding: InitialBinding(),
      getPages: AppPages.pages,
      initialRoute: AppPages.initial,
    );
  }
}
