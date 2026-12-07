import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/features/auth/login_controller.dart';

/// Clean, open Login Screen with instant demo accounts and robust inline validation.
class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = controller.authController;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Get.back(),
          tooltip: 'Back to Welcome',
        ),
        title: const Text('Sign In'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.spacingLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen header
              Text('Welcome back', style: AppTextStyles.headingLarge),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                'Sign in with your campus credentials to access live shuttle schedules.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              // Demo accounts quick-selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quick Demo Accounts',
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Tap to prefill',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              // Preset account chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Obx(
                  () => Row(
                    children: authController.demoUsers.map((user) {
                      final isSelected =
                          controller.activePreset.value?.id == user.id;
                      return Padding(
                        padding: const EdgeInsets.only(
                          right: AppDimensions.spacingSm,
                        ),
                        child: _DemoPresetChip(
                          user: user,
                          isSelected: isSelected,
                          onTap: () => controller.quickFill(user),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              // Inline error banner
              Obx(() {
                final error = authController.errorMessage.value;
                if (error == null) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(
                    bottom: AppDimensions.spacingLg,
                  ),
                  padding: const EdgeInsets.all(AppDimensions.spacingMd),
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: AppDimensions.iconSizeMd,
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: Text(
                          error,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: authController.clearError,
                        child: const Icon(
                          Icons.close_rounded,
                          color: AppColors.error,
                          size: AppDimensions.iconSizeSm,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Form inputs (Open layout, not wrapped in giant card)
              Obx(
                () => AppTextField(
                  controller: controller.emailController,
                  focusNode: controller.emailFocus,
                  label: 'University Email',
                  hint: 'user@university.edu',
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  errorText: controller.emailError.value,
                  onChanged: (_) {
                    if (controller.emailError.value != null) {
                      controller.emailError.value = null;
                    }
                    authController.clearError();
                  },
                  onSubmitted: (_) {
                    controller.passwordFocus.requestFocus();
                  },
                ),
              ),

              const SizedBox(height: AppDimensions.spacingLg),

              Obx(
                () => AppTextField(
                  controller: controller.passwordController,
                  focusNode: controller.passwordFocus,
                  label: 'Password',
                  hint: 'Enter your password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: !authController.isPasswordVisible.value,
                  textInputAction: TextInputAction.done,
                  errorText: controller.passwordError.value,
                  suffixIcon: authController.isPasswordVisible.value
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  onSuffixTap: authController.togglePasswordVisibility,
                  onChanged: (_) {
                    if (controller.passwordError.value != null) {
                      controller.passwordError.value = null;
                    }
                    authController.clearError();
                  },
                  onSubmitted: (_) => controller.submit(),
                ),
              ),

              // Forgot password button
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: AppDimensions.spacingSm,
                    bottom: AppDimensions.spacingLg,
                  ),
                  child: GestureDetector(
                    onTap: controller.goToForgotPassword,
                    child: Text(
                      'Forgot Password?',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              // Primary submit button
              Obx(
                () => AppButton(
                  label: 'Sign In',
                  isLoading: authController.isLoading.value,
                  onPressed: controller.submit,
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              // Explanatory prototype note
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: AppDimensions.iconSizeSm,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Expanded(
                      child: Text(
                        'Demo Prototype: Use any demo chip above to test different roles and account statuses (active, pending review, disabled, unauthorized).',
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoPresetChip extends StatelessWidget {
  const _DemoPresetChip({
    required this.user,
    required this.isSelected,
    required this.onTap,
  });

  final UserModel user;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusSuffix = user.isPending
        ? ' (Pending)'
        : user.isDisabled
        ? ' (Disabled)'
        : user.isUnauthorized
        ? ' (Unauth)'
        : '';

    return ActionChip(
      onPressed: onTap,
      backgroundColor: isSelected ? AppColors.softMint : AppColors.surface,
      side: BorderSide(
        color: isSelected ? AppColors.primaryGreen : AppColors.border,
        width: isSelected ? 1.5 : 1.0,
      ),
      avatar: Icon(
        user.role.icon,
        size: AppDimensions.iconSizeSm,
        color: isSelected ? AppColors.primaryGreen : AppColors.textSecondary,
      ),
      label: Text(
        '${user.role.shortLabel}$statusSuffix',
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? AppColors.primaryGreen : AppColors.textPrimary,
        ),
      ),
    );
  }
}
