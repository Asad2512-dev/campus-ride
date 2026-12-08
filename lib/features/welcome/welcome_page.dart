import 'package:campusride/features/auth/login_form.dart';
import 'package:campusride/core/widgets/campusride_brand.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/features/welcome/welcome_controller.dart';

/// Welcome screen introducing CampusRide with demo role access.
class WelcomePage extends GetView<WelcomeController> {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: AppDimensions.spacingXl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const CampusRideBrand(size: 64),
                        const SizedBox(height: AppDimensions.spacingXxl),
                        Text(
                          'Campus mobility,\nsimplified.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headingLarge.copyWith(
                            height: 1.15,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        Text(
                          'Track shuttles in real-time, view arrival countdowns, and plan routes across campus.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingXl),
                        Text(
                          'Select Demo Role',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        Obx(
                          () => Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final role in UserRole.values) ...[
                                if (role != UserRole.values.first)
                                  const SizedBox(
                                    width: AppDimensions.spacingSm,
                                  ),
                                Expanded(
                                  child: _RoleButton(
                                    role: role,
                                    isSelected: controller.selectedRole == role,
                                    onTap: () => controller.selectRole(role),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingXl),
                        const LoginForm(),
                        const SizedBox(height: AppDimensions.spacingLg),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'or try a demo',
                                style: AppTextStyles.bodySmall,
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        Obx(
                          () => AppButton(
                            label:
                                'Continue as Demo ${controller.selectedRole.displayName}',
                            variant: AppButtonVariant.outlined,
                            icon: Icons.arrow_forward_rounded,
                            isLoading:
                                controller.authController.isLoading.value,
                            onPressed: controller.continueWithSelectedRole,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        Text(
                          'Demo access • No password needed',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  final UserRole role;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      label: role.displayName,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.softMint : AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              border: Border.all(
                color: isSelected ? AppColors.primaryGreen : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected ? role.activeIcon : role.icon,
                  size: AppDimensions.iconSizeLg,
                  color: isSelected
                      ? AppColors.primaryGreen
                      : AppColors.textSecondary,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Text(
                  role.shortLabel,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.forestGreen
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
