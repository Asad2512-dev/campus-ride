import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/core/constants/app_durations.dart';

/// Splash screen controller.
/// Handles startup initialization sequence and navigates to Welcome.
class SplashController extends GetxController {
  final isReady = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    // Tasteful brief startup delay for branding and resource caching
    await Future.delayed(AppDurations.splash);
    isReady.value = true;
    Get.offNamed(AppRoutes.welcome);
  }
}
