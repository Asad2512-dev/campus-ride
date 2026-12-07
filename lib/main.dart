import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:campusride/app/app.dart';
import 'package:campusride/core/theme/app_text_styles.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Force light mode and transparent status bar
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
  );

  // Lock to portrait on phones
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize font family cache
  AppTextStyles.init();

  runApp(const CampusRideApp());
}
