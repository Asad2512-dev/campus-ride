import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/features/admin/admin_binding.dart';
import 'package:campusride/features/admin/admin_shell_page.dart';
import 'package:campusride/features/admin/screens/admin_assignments_screen.dart';
import 'package:campusride/features/admin/screens/admin_bus_detail_page.dart';
import 'package:campusride/features/admin/screens/admin_bus_form_page.dart';
import 'package:campusride/features/admin/screens/admin_buses_screen.dart';
import 'package:campusride/features/admin/screens/admin_live_fleet_screen.dart';
import 'package:campusride/features/admin/screens/admin_route_form_page.dart';
import 'package:campusride/features/admin/screens/admin_route_stops_page.dart';
import 'package:campusride/features/admin/screens/admin_routes_screen.dart';
import 'package:campusride/features/admin/screens/admin_user_form_page.dart';
import 'package:campusride/features/admin/screens/admin_users_screen.dart';
import 'package:campusride/features/auth/account_status_controller.dart';
import 'package:campusride/features/auth/account_status_page.dart';
import 'package:campusride/features/auth/forgot_password_controller.dart';
import 'package:campusride/features/auth/forgot_password_page.dart';
import 'package:campusride/features/auth/login_controller.dart';
import 'package:campusride/features/auth/login_page.dart';
import 'package:campusride/features/driver/driver_binding.dart';
import 'package:campusride/features/driver/driver_shell_page.dart';
import 'package:campusride/features/driver/screens/driver_assigned_route_screen.dart';
import 'package:campusride/features/driver/screens/driver_report_issue_screen.dart';
import 'package:campusride/features/navigation_test/navigation_test_binding.dart';
import 'package:campusride/features/navigation_test/navigation_test_page.dart';
import 'package:campusride/features/splash/splash_binding.dart';
import 'package:campusride/features/splash/splash_page.dart';
import 'package:campusride/features/student/screens/bus_details_screen.dart';
import 'package:campusride/features/student/screens/help_complaints_screen.dart';
import 'package:campusride/features/student/screens/live_tracking_screen.dart';
import 'package:campusride/features/student/screens/notifications_screen.dart';
import 'package:campusride/features/student/screens/route_stops_screen.dart';
import 'package:campusride/features/student/screens/student_profile_screen.dart';
import 'package:campusride/features/student/screens/trip_status_screen.dart';
import 'package:campusride/features/student/student_binding.dart';
import 'package:campusride/features/student/student_shell_page.dart';
import 'package:campusride/features/welcome/welcome_binding.dart';
import 'package:campusride/features/welcome/welcome_page.dart';

/// Centralized page registry for GetX routing.
abstract final class AppPages {
  static const initial = AppRoutes.splash;

  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
      binding: SplashBinding(),
      transition: Transition.fade,
    ),
    GetPage(
      name: AppRoutes.welcome,
      page: () => const WelcomePage(),
      binding: WelcomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.signIn,
      page: () => const LoginPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ForgotPasswordController>(() => ForgotPasswordController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.accountStatus,
      page: () => const AccountStatusPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AccountStatusController>(() => AccountStatusController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.studentHome,
      page: () => const StudentShellPage(),
      binding: StudentBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.routesList,
      page: () => const RouteStopsScreen(),
      binding: StudentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.busDetails,
      page: () => const BusDetailsScreen(),
      binding: StudentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.tracking,
      page: () => const LiveTrackingScreen(),
      binding: StudentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
      binding: StudentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.tripStatus,
      page: () => const TripStatusScreen(),
      binding: StudentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.complaints,
      page: () => const HelpComplaintsScreen(),
      binding: StudentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const StudentProfileScreen(),
      binding: StudentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.driverHome,
      page: () => const DriverShellPage(),
      binding: DriverBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.driverRoute,
      page: () => const DriverAssignedRouteScreen(),
      binding: DriverBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.driverReportIssue,
      page: () => const DriverReportIssueScreen(),
      binding: DriverBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminHome,
      page: () => const AdminShellPage(),
      binding: AdminBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.adminUsers,
      page: () => const AdminUsersScreen(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminUserForm,
      page: () => const AdminUserFormPage(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminBuses,
      page: () => const AdminBusesScreen(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminBusForm,
      page: () => const AdminBusFormPage(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminBusDetail,
      page: () => const AdminBusDetailPage(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminRoutes,
      page: () => const AdminRoutesScreen(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminRouteForm,
      page: () => const AdminRouteFormPage(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminRouteStops,
      page: () => const AdminRouteStopsPage(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminAssignments,
      page: () => const AdminAssignmentsScreen(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.adminFleet,
      page: () => const AdminLiveFleetScreen(),
      binding: AdminBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.navigationTest,
      page: () => const NavigationTestPage(),
      binding: NavigationTestBinding(),
      transition: Transition.fadeIn,
    ),
  ];
}
