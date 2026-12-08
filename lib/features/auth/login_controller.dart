import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Controller handling Login form state, input validation, and quick demo credentials.
class LoginController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  late final FocusNode emailFocus;
  late final FocusNode passwordFocus;

  final RxnString emailError = RxnString();
  final RxnString passwordError = RxnString();

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    emailFocus = FocusNode();
    passwordFocus = FocusNode();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.onClose();
  }

  bool _validateInputs() {
    bool isValid = true;
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty) {
      emailError.value = 'University email is required';
      isValid = false;
    } else if (!email.contains('@') || !email.contains('.')) {
      emailError.value = 'Please enter a valid university email address';
      isValid = false;
    } else {
      emailError.value = null;
    }

    if (password.isEmpty) {
      passwordError.value = 'Password is required';
      isValid = false;
    } else if (password.length < 6) {
      passwordError.value = 'Password must be at least 6 characters';
      isValid = false;
    } else {
      passwordError.value = null;
    }

    return isValid;
  }

  Future<void> submit() async {
    // Unfocus keyboard
    emailFocus.unfocus();
    passwordFocus.unfocus();

    if (!_validateInputs()) {
      return;
    }

    await authController.signInWithEmailPassword(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );
  }

  void goToForgotPassword() {
    authController.resetForgotPasswordState();
    Get.toNamed(
      AppRoutes.forgotPassword,
      arguments: emailController.text.trim(),
    );
  }
}
