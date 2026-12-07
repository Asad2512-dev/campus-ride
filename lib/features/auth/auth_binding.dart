import 'package:get/get.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Dependency injection binding for authentication services.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}
