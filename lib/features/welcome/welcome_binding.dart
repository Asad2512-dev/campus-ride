import 'package:campusride/features/auth/login_controller.dart';
import 'package:get/get.dart';
import 'package:campusride/features/auth/auth_controller.dart';
import 'package:campusride/features/welcome/welcome_controller.dart';

/// Dependency injection for the Welcome page.
class WelcomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthController>()) {
      Get.put<AuthController>(AuthController(), permanent: true);
    }
    Get.lazyPut<LoginController>(() => LoginController());
    Get.lazyPut<WelcomeController>(() => WelcomeController());
  }
}
