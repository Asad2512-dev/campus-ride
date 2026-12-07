import 'package:get/get.dart';
import 'package:campusride/features/navigation_test/navigation_test_controller.dart';

class NavigationTestBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(NavigationTestController());
  }
}
