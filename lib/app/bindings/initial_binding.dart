import 'package:get/get.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// App-wide dependency injection initialized at app startup.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}
