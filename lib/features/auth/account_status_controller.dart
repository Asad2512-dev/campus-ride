import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/data/models/account_status.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Controller managing account verification and status state views.
class AccountStatusController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  late final Rx<AccountStatus> activeStatus;

  @override
  void onInit() {
    super.onInit();
    final argStatus = Get.arguments is AccountStatus
        ? Get.arguments as AccountStatus
        : authController.currentUser.value?.status ??
              AccountStatus.pendingApproval;

    activeStatus = Rx<AccountStatus>(argStatus);
  }

  void switchStatus(AccountStatus status) {
    activeStatus.value = status;
  }

  /// Interactive prototype capability to simulate instant admin approval
  Future<void> simulateApproval() async {
    // Switch to active student demo
    await authController.signInWithDemoRole(
      authController.currentUser.value?.role ??
          authController.selectedDemoRole.value,
    );
  }

  Future<void> switchAccountOrSignOut() async {
    await authController.signOut();
  }

  void backToWelcome() {
    Get.offAllNamed(AppRoutes.welcome);
  }
}
