import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Controller managing the password recovery flow and demo submission state.
class ForgotPasswordController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  late final TextEditingController emailController;
  late final FocusNode emailFocus;

  final RxnString emailError = RxnString();
  final RxBool isSubmitted = false.obs;
  final RxString sentEmail = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final initialEmail = Get.arguments is String ? Get.arguments as String : '';
    emailController = TextEditingController(
      text: initialEmail.isNotEmpty
          ? initialEmail
          : 'alex.student@campusride.edu',
    );
    emailFocus = FocusNode();
  }

  @override
  void onClose() {
    emailController.dispose();
    emailFocus.dispose();
    super.onClose();
  }

  bool _validateEmail() {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      emailError.value = 'Please enter your university email';
      return false;
    }
    if (!email.contains('@') || !email.contains('.')) {
      emailError.value = 'Please enter a valid email address';
      return false;
    }
    emailError.value = null;
    return true;
  }

  Future<void> submit() async {
    emailFocus.unfocus();
    if (!_validateEmail()) return;

    final targetEmail = emailController.text.trim();
    final success = await authController.requestPasswordReset(targetEmail);
    if (success) {
      sentEmail.value = targetEmail;
      isSubmitted.value = true;
    }
  }

  void resetAndRetry() {
    isSubmitted.value = false;
    authController.clearError();
  }

  void backToSignIn() {
    Get.back();
  }
}
