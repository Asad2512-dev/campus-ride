import 'package:campusride/core/widgets/sign_out_dialog.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/data/models/account_status.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/data/repositories/auth_repository.dart';
import 'package:campusride/data/repositories/mock_auth_repository.dart';

/// GetX authentication controller for session state and demo role routing.
class AuthController extends GetxController {
  AuthController({AuthRepository? authRepository})
    : _repository = authRepository ?? MockAuthRepository();

  final AuthRepository _repository;

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final Rx<UserRole> selectedDemoRole = UserRole.student.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxBool isPasswordVisible = false.obs;

  // Password reset state
  final RxBool isResetSuccess = false.obs;
  final RxString resetSentEmail = ''.obs;

  // Account status inspection state
  final Rx<AccountStatus> previewStatus = AccountStatus.pendingApproval.obs;

  List<UserModel> get demoUsers => _repository.demoUsers;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void setSelectedRole(UserRole role) {
    selectedDemoRole.value = role;
  }

  void setPreviewStatus(AccountStatus status) {
    previewStatus.value = status;
  }

  void clearError() {
    errorMessage.value = null;
  }

  void resetForgotPasswordState() {
    isResetSuccess.value = false;
    resetSentEmail.value = '';
    errorMessage.value = null;
  }

  /// Direct one-click login for demo roles.
  Future<void> signInWithDemoRole(UserRole role) async {
    try {
      isLoading.value = true;
      clearError();

      final user = await _repository.signInWithDemoRole(role);
      currentUser.value = user;

      _handleNavigationAfterAuth(user);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign in with a specific demo user (including pending / disabled / unauthorized).
  Future<void> signInWithDemoUser(UserModel user) async {
    try {
      isLoading.value = true;
      clearError();

      final loggedIn = await _repository.signInWithDemoUser(user);
      currentUser.value = loggedIn;

      _handleNavigationAfterAuth(loggedIn);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Authenticate with email and password.
  Future<bool> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      clearError();

      final user = await _repository.signInWithEmailPassword(
        email: email,
        password: password,
      );
      currentUser.value = user;

      _handleNavigationAfterAuth(user);
      return true;
    } on AuthException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Submit simulated password reset instructions.
  Future<bool> requestPasswordReset(String email) async {
    try {
      isLoading.value = true;
      clearError();

      await _repository.sendPasswordResetEmail(email);
      resetSentEmail.value = email.trim();
      isResetSuccess.value = true;
      return true;
    } on AuthException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (e) {
      errorMessage.value = 'Unable to send reset instructions. Please retry.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  bool _signOutPending = false;

  /// Confirm before ending a session, regardless of which screen requested it.
  Future<void> signOut() async {
    if (_signOutPending || isLoading.value) return;
    _signOutPending = true;
    try {
      final confirmed = await Get.dialog<bool>(const SignOutDialog());
      if (confirmed != true) return;

      isLoading.value = true;
      clearError();
      await _repository.signOut();
      currentUser.value = null;
      Get.offAllNamed(AppRoutes.welcome);
    } catch (_) {
      errorMessage.value = 'Unable to sign out. Please try again.';
      Get.snackbar(
        'Sign out failed',
        errorMessage.value!,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
      _signOutPending = false;
    }
  }

  /// Routes to the proper destination based on status and role.
  void _handleNavigationAfterAuth(UserModel user) {
    if (user.status != AccountStatus.active) {
      previewStatus.value = user.status;
      Get.toNamed(AppRoutes.accountStatus, arguments: user.status);
      return;
    }

    final destination = switch (user.role) {
      UserRole.student => AppRoutes.studentHome,
      UserRole.parent => AppRoutes.parentHome,
      UserRole.driver => AppRoutes.driverHome,
      UserRole.admin => AppRoutes.adminHome,
    };

    Get.offAllNamed(destination);
  }
}
