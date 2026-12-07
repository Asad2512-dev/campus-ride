import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/widgets/app_bottom_navigation.dart';
import 'package:campusride/features/student/screens/live_tracking_screen.dart';
import 'package:campusride/features/student/screens/notifications_screen.dart';
import 'package:campusride/features/student/screens/student_home_screen.dart';
import 'package:campusride/features/student/screens/student_profile_screen.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Student navigation shell hosting the 4 primary tabs: Home, Track, Notifications, Profile.
class StudentShellPage extends GetView<StudentController> {
  const StudentShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: controller.currentTabIndex.value,
          children: const [
            StudentHomeScreen(),
            LiveTrackingScreen(),
            NotificationsScreen(),
            StudentProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() {
        final unread = controller.unreadNotificationsCount;

        return AppBottomNavigation(
          currentIndex: controller.currentTabIndex.value,
          onTap: controller.changeTab,
          items: [
            const AppBottomNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Home',
            ),
            const AppBottomNavItem(
              icon: Icons.near_me_outlined,
              activeIcon: Icons.near_me_rounded,
              label: 'Track',
            ),
            AppBottomNavItem(
              icon: unread > 0
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none_rounded,
              activeIcon: unread > 0
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_rounded,
              label: unread > 0 ? 'Alerts ($unread)' : 'Alerts',
            ),
            const AppBottomNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
            ),
          ],
        );
      }),
    );
  }
}
