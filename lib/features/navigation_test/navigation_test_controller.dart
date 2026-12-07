import 'package:get/get.dart';

/// Controller for the navigation test page.
/// Demonstrates reactive state and bottom navigation.
class NavigationTestController extends GetxController {
  final currentTabIndex = 0.obs;

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  /// Simulates a mock action with visual feedback.
  void simulateMockAction(String action) {
    Get.snackbar(
      'Mock Action',
      '"$action" simulated successfully.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }
}
