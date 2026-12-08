import 'package:campusride/core/widgets/campusride_brand.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/features/auth/forgot_password_controller.dart';

/// Forgot Password screen featuring inline form validation and a clear simulated success view.
class ForgotPasswordPage extends GetView<ForgotPasswordController> {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Get.back(),
          tooltip: 'Back to Sign In',
        ),
        title: const Text('Reset Password'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.spacingLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CampusRideBrand(size: 64),
              const SizedBox(height: AppDimensions.spacingXxl),
              Obx(() {
                if (controller.isSubmitted.value) {
                  return _SuccessView(
                    email: controller.sentEmail.value,
                    onBackToSignIn: controller.backToSignIn,
                    onSendAnother: controller.resetAndRetry,
                  );
                }
                return _RequestForm(controller: controller);
              }),
            ],
          ),
        ),
      ),
    );
  }
}

/// Active request form when user has not yet submitted.
class _RequestForm extends StatelessWidget {
  const _RequestForm({required this.controller});

  final ForgotPasswordController controller;

  @override
  Widget build(BuildContext context) {
    final authController = controller.authController;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Demo mode banner badge
        const AppStatusBadge(
          label: 'Demo Mode • Simulated Action',
          type: StatusType.neutral,
          icon: Icons.science_outlined,
        ),
        const SizedBox(height: AppDimensions.spacingLg),

        Text('Forgot your password?', style: AppTextStyles.headingLarge),
        const SizedBox(height: AppDimensions.spacingXs),
        Text(
          'Enter the email associated with your campus account and we’ll simulate sending recovery instructions.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: AppDimensions.spacingXl),

        // Quick demo email chips
        Text(
          'Quick test emails:',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Wrap(
          spacing: AppDimensions.spacingSm,
          runSpacing: AppDimensions.spacingXs,
          children: [
            _QuickEmailChip(
              label: 'Student demo',
              email: 'alex.student@campusride.edu',
              onTap: () {
                controller.emailController.text = 'alex.student@campusride.edu';
                controller.emailError.value = null;
              },
            ),
            _QuickEmailChip(
              label: 'Driver demo',
              email: 'marcus.driver@campusride.edu',
              onTap: () {
                controller.emailController.text =
                    'marcus.driver@campusride.edu';
                controller.emailError.value = null;
              },
            ),
            _QuickEmailChip(
              label: 'Admin demo',
              email: 'clara.admin@campusride.edu',
              onTap: () {
                controller.emailController.text = 'clara.admin@campusride.edu';
                controller.emailError.value = null;
              },
            ),
          ],
        ),

        const SizedBox(height: AppDimensions.spacingXl),

        // Inline error banner
        Obx(() {
          final error = authController.errorMessage.value;
          if (error == null) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.only(bottom: AppDimensions.spacingLg),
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
              ],
            ),
          );
        }),

        // Email text field
        Obx(
          () => AppTextField(
            controller: controller.emailController,
            focusNode: controller.emailFocus,
            label: 'Campus Email',
            hint: 'you@university.edu',
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            errorText: controller.emailError.value,
            onChanged: (_) {
              if (controller.emailError.value != null) {
                controller.emailError.value = null;
              }
            },
            onSubmitted: (_) => controller.submit(),
          ),
        ),

        const SizedBox(height: AppDimensions.spacingXl),

        // Submit button
        Obx(
          () => AppButton(
            label: 'Send Reset Instructions',
            isLoading: authController.isLoading.value,
            onPressed: controller.submit,
          ),
        ),

        const SizedBox(height: AppDimensions.spacingMd),

        // Back to login
        AppButton(
          label: 'Back to Sign In',
          variant: AppButtonVariant.text,
          onPressed: controller.backToSignIn,
        ),
      ],
    );
  }
}

/// Simulated submission success view.
class _SuccessView extends StatelessWidget {
  const _SuccessView({
    required this.email,
    required this.onBackToSignIn,
    required this.onSendAnother,
  });

  final String email;
  final VoidCallback onBackToSignIn;
  final VoidCallback onSendAnother;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: AppDimensions.spacingXl),
        // Big success indicator icon
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
            color: AppColors.softMint,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_outlined,
            size: 42,
            color: AppColors.primaryGreen,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXl),

        Text(
          'Reset Link Dispatched',
          style: AppTextStyles.headingLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Text(
          'Password recovery instructions were generated for:',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            email,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.forestGreen,
            ),
          ),
        ),

        const SizedBox(height: AppDimensions.spacingXl),

        // Simulated details box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: AppDimensions.iconSizeSm,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Text(
                    'Simulated Security Payload',
                    style: AppTextStyles.labelMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                '• Token validity: 15 minutes\n'
                '• Destination: Mock transit relay\n'
                '• Real emails are disabled in frontend prototyping mode',
                style: AppTextStyles.bodySmall.copyWith(
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppDimensions.spacingXxl),

        // Action buttons
        AppButton(label: 'Return to Sign In', onPressed: onBackToSignIn),
        const SizedBox(height: AppDimensions.spacingMd),
        AppButton(
          label: 'Send to Another Address',
          variant: AppButtonVariant.outlined,
          onPressed: onSendAnother,
        ),
        const SizedBox(height: AppDimensions.spacingLg),
      ],
    );
  }
}

class _QuickEmailChip extends StatelessWidget {
  const _QuickEmailChip({
    required this.label,
    required this.email,
    required this.onTap,
  });

  final String label;
  final String email;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.border),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
