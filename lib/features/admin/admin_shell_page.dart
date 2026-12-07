import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/widgets/app_bottom_navigation.dart';
import 'package:campusride/features/admin/admin_controller.dart';
import 'package:campusride/features/admin/screens/admin_dashboard_screen.dart';
import 'package:campusride/features/admin/screens/admin_live_fleet_screen.dart';
import 'package:campusride/features/admin/screens/admin_management_hub_screen.dart';
import 'package:campusride/features/admin/screens/admin_profile_menu_screen.dart';

/// Admin navigation shell hosting the 4 primary bottom navigation tabs:
/// Overview, Fleet, Management, and Profile/Menu.
class AdminShellPage extends GetView<AdminController> {
  const AdminShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: controller.currentTabIndex.value,
          children: const [
            AdminDashboardScreen(),
            AdminLiveFleetScreen(),
            AdminManagementHubScreen(),
            AdminProfileMenuScreen(),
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
              label: 'Overview',
            ),
            AppBottomNavItem(
              icon: Icons.map_outlined,
              activeIcon: Icons.map_rounded,
              label: 'Fleet',
            ),
            AppBottomNavItem(
              icon: Icons.tune_rounded,
              activeIcon: Icons.tune_rounded,
              label: 'Management',
            ),
            AppBottomNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
