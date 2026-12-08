import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/features/welcome/welcome_controller.dart';

/// Welcome screen introducing CampusRide with 1-click demo role access.
class WelcomePage extends GetView<WelcomeController> {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.pagePaddingV,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppDimensions.spacingSm),
              // Brand header pill
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: AppStatusBadge(
                      label: 'Campus Transit',
                      type: StatusType.neutral,
                      icon: Icons.hub_outlined,
                    ),
                  ),
                  SizedBox(width: AppDimensions.spacingSm),
                  Text(
                    'v1.0 • Prototype',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingLg),

              // Transit illustration banner
              const _TransitGraphicBanner(),

              const SizedBox(height: AppDimensions.spacingXl),

              // Heading & introduction
              Text(
                'Campus mobility,\nsimplified.',
                style: AppTextStyles.displayLarge.copyWith(
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                'Track shuttles in real-time, view arrival countdowns, and plan routes across halls, dorms, and transit hubs.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              // Demo Role Selector Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Select Demo Role',
                      style: AppTextStyles.labelLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Text(
                    'No password needed',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              // Role cards
              Obx(
                () => Column(
                  children: [
                    _RoleCard(
                      role: UserRole.student,
                      isSelected: controller.selectedRole == UserRole.student,
                      subtitle: 'Track routes, stops & arrival times on campus',
                      badgeText: 'Passenger',
                      onTap: () => controller.selectRole(UserRole.student),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    _RoleCard(
                      role: UserRole.parent,
                      isSelected: controller.selectedRole == UserRole.parent,
                      subtitle: UserRole.parent.description,
                      badgeText: 'Guardian',
                      onTap: () => controller.selectRole(UserRole.parent),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    _RoleCard(
                      role: UserRole.driver,
                      isSelected: controller.selectedRole == UserRole.driver,
                      subtitle:
                          'Broadcast GPS telemetry, line status & capacity',
                      badgeText: 'Operator',
                      onTap: () => controller.selectRole(UserRole.driver),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    _RoleCard(
                      role: UserRole.admin,
                      isSelected: controller.selectedRole == UserRole.admin,
                      subtitle:
                          'Fleet dispatching, schedule audits & analytics',
                      badgeText: 'Dispatcher',
                      onTap: () => controller.selectRole(UserRole.admin),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              // Primary CTA
              Obx(
                () => AppButton(
                  label:
                      'Continue as Demo ${controller.selectedRole.displayName}',
                  icon: Icons.arrow_forward_rounded,
                  isLoading: controller.authController.isLoading.value,
                  onPressed: controller.continueWithSelectedRole,
                ),
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              // Secondary CTA
              AppButton(
                label: 'Sign In with Email & Password',
                variant: AppButtonVariant.outlined,
                icon: Icons.mail_outline_rounded,
                onPressed: controller.goToSignIn,
              ),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),
              const SizedBox(height: AppDimensions.spacingMd),

              // Quick prototype navigation utilities
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppDimensions.spacingSm,
                runSpacing: AppDimensions.spacingXs,
                children: [
                  TextButton.icon(
                    onPressed: controller.goToAccountStatus,
                    icon: const Icon(
                      Icons.shield_outlined,
                      size: AppDimensions.iconSizeSm,
                      color: AppColors.textSecondary,
                    ),
                    label: Text(
                      'Account Statuses',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: controller.goToNavTest,
                    icon: const Icon(
                      Icons.palette_outlined,
                      size: AppDimensions.iconSizeSm,
                      color: AppColors.textSecondary,
                    ),
                    label: Text(
                      'Design System',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSm),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom branded transit illustration widget.
class _TransitGraphicBanner extends StatelessWidget {
  const _TransitGraphicBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                decoration: BoxDecoration(
                  color: AppColors.forestGreen,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  color: AppColors.textOnPrimary,
                  size: AppDimensions.iconSizeLg,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Blue Line Shuttle #04',
                      style: AppTextStyles.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingXs),
                        Expanded(
                          child: Text(
                            'On route to Student Union • 3 min away',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          // Route progress line with 3 stops
          Row(
            children: [
              _StopPoint(name: 'North Quad', isPassed: true),
              _RouteSegment(isTraversed: true),
              _StopPoint(name: 'Library', isPassed: true),
              _RouteSegment(isTraversed: false),
              _StopPoint(name: 'Student Union', isPassed: false),
            ],
          ),
        ],
      ),
    );
  }
}

class _StopPoint extends StatelessWidget {
  const _StopPoint({required this.name, required this.isPassed});

  final String name;
  final bool isPassed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: isPassed ? AppColors.primaryGreen : AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: isPassed ? AppColors.primaryGreen : AppColors.disabled,
                width: 2,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteSegment extends StatelessWidget {
  const _RouteSegment({required this.isTraversed});

  final bool isTraversed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.only(bottom: 16),
        color: isTraversed ? AppColors.primaryGreen : AppColors.border,
      ),
    );
  }
}

/// Selectable Role Card component.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.isSelected,
    required this.subtitle,
    required this.badgeText,
    required this.onTap,
  });

  final UserRole role;
  final bool isSelected;
  final String subtitle;
  final String badgeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingMd,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.softMint : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(
            color: isSelected ? AppColors.primaryGreen : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryGreen
                    : AppColors.disabledBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(
                role.icon,
                size: AppDimensions.iconSizeMd,
                color: isSelected
                    ? AppColors.textOnPrimary
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          role.displayName,
                          style: AppTextStyles.titleSmall.copyWith(
                            color: isSelected
                                ? AppColors.forestGreen
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.surface
                              : AppColors.disabledBackground,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.primaryGreen
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.primaryGreen : AppColors.disabled,
              size: AppDimensions.iconSizeMd,
            ),
          ],
        ),
      ),
    );
  }
}
