import 'package:get/get.dart';
import 'package:campusride/data/repositories/admin_repository.dart';
import 'package:campusride/data/repositories/mock_admin_repository.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Dependency injection binding for the Admin experience.
class AdminBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AdminRepository>()) {
      Get.lazyPut<AdminRepository>(() => MockAdminRepository.shared);
    }
    if (!Get.isRegistered<AdminController>()) {
      Get.lazyPut<AdminController>(
        () => AdminController(repository: Get.find<AdminRepository>()),
      );
    }
  }
}
