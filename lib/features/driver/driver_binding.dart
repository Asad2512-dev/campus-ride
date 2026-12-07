import 'package:get/get.dart';
import 'package:campusride/features/driver/driver_controller.dart';

/// Dependency injection binding for the Driver experience.
class DriverBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DriverController>(() => DriverController(), fenix: true);
  }
}
