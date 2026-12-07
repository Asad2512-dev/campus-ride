import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Controller for Welcome screen interactions and demo role routing.
class WelcomeController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  UserRole get selectedRole => authController.selectedDemoRole.value;

  void selectRole(UserRole role) {
    authController.setSelectedRole(role);
  }

  Future<void> continueWithSelectedRole() async {
    await authController.signInWithDemoRole(
      authController.selectedDemoRole.value,
    );
  }

  void goToSignIn() {
    Get.toNamed(AppRoutes.signIn);
  }

  void goToAccountStatus() {
    Get.toNamed(AppRoutes.accountStatus);
  }

  void goToNavTest() {
    Get.toNamed(AppRoutes.navigationTest);
  }
}
