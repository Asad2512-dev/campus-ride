import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Controller handling Login form state, input validation, and quick demo credentials.
class LoginController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  final formKey = GlobalKey<FormState>();
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  late final FocusNode emailFocus;
  late final FocusNode passwordFocus;

  final RxnString emailError = RxnString();
  final RxnString passwordError = RxnString();
  final Rxn<UserModel> activePreset = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    emailFocus = FocusNode();
    passwordFocus = FocusNode();

    // Default pre-fill with active demo student for frictionless evaluation
    quickFill(authController.demoUsers.first);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.onClose();
  }

  void quickFill(UserModel user) {
    activePreset.value = user;
    emailController.text = user.email;
    passwordController.text = 'campus2026';
    emailError.value = null;
    passwordError.value = null;
    authController.clearError();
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
