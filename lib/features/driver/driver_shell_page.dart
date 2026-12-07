import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/widgets/app_bottom_navigation.dart';
import 'package:campusride/features/driver/driver_controller.dart';
import 'package:campusride/features/driver/screens/driver_active_trip_screen.dart';
import 'package:campusride/features/driver/screens/driver_home_screen.dart';
import 'package:campusride/features/driver/screens/driver_trip_history_screen.dart';

/// Driver navigation shell hosting the 3 primary bottom navigation tabs:
/// Home, Active Trip, and History.
class DriverShellPage extends GetView<DriverController> {
  const DriverShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: controller.currentTabIndex.value,
          children: const [
            DriverHomeScreen(),
            DriverActiveTripScreen(),
            DriverTripHistoryScreen(),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => AppBottomNavigation(
          currentIndex: controller.currentTabIndex.value,
          onTap: controller.changeTab,
          items: const [
            AppBottomNavItem(
              icon: Icons.dashboard_outlined,
              activeIcon: Icons.dashboard_rounded,
              label: 'Home',
            ),
            AppBottomNavItem(
              icon: Icons.navigation_outlined,
              activeIcon: Icons.navigation_rounded,
              label: 'Active Trip',
            ),
            AppBottomNavItem(
              icon: Icons.history_rounded,
              activeIcon: Icons.history_rounded,
              label: 'History',
            ),
          ],
        ),
      ),
    );
  }
}
