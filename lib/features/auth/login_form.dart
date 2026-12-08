import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/features/auth/login_controller.dart';

/// Email sign-in shown directly on the welcome screen.
class LoginForm extends GetView<LoginController> {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = controller.authController;
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(() {
            final error = auth.errorMessage.value;
            if (error == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            );
          }),
          Obx(
            () => AppTextField(
              controller: controller.emailController,
              focusNode: controller.emailFocus,
              label: 'Email',
              hint: 'you@university.edu',
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email,
              ],
              errorText: controller.emailError.value,
              onChanged: (_) {
                controller.emailError.value = null;
                auth.clearError();
              },
              onSubmitted: (_) => controller.passwordFocus.requestFocus(),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Obx(
            () => AppTextField(
              controller: controller.passwordController,
              focusNode: controller.passwordFocus,
              label: 'Password',
              hint: 'Enter your password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: !auth.isPasswordVisible.value,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              errorText: controller.passwordError.value,
              suffixIcon: auth.isPasswordVisible.value
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              onSuffixTap: auth.togglePasswordVisibility,
              onChanged: (_) {
                controller.passwordError.value = null;
                auth.clearError();
              },
              onSubmitted: (_) {
                if (!auth.isLoading.value) controller.submit();
              },
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: controller.goToForgotPassword,
              child: const Text('Forgot Password?'),
            ),
          ),
          Obx(
            () => AppButton(
              label: 'Sign In',
              isLoading: auth.isLoading.value,
              onPressed: controller.submit,
            ),
          ),
        ],
      ),
    );
  }
}
