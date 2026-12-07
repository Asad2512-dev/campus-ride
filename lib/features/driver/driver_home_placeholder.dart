import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_list_tile.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Temporary placeholder destination for the Driver console experience.
class DriverHomePlaceholder extends StatelessWidget {
  const DriverHomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Driver Operations Console'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign Out / Switch Demo',
            onPressed: authController.signOut,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
          children: [
            const SizedBox(height: AppDimensions.spacingSm),
            // Driver profile card
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.forestGreen,
                    child: Text(
                      user?.initials ?? 'MV',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              user?.name ?? 'Marcus Vance',
                              style: AppTextStyles.titleMedium,
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            const AppStatusBadge(
                              label: 'On Shift',
                              type: StatusType.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Badge: ${user?.identifier ?? "DRV-401-B"}',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.department ?? 'Route Blue #4',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primaryGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.spacingXl),

            Text('Assigned Vehicle & Shift', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppDimensions.spacingSm),

            AppListTile(
              title: 'Shuttle #04 (Blue Line)',
              subtitle: 'Active Route: North Quad ⇄ South Campus Dorms',
              leading: const Icon(
                Icons.directions_bus_rounded,
                color: AppColors.primaryGreen,
              ),
              trailing: const AppStatusBadge(
                label: 'Broadcasting',
                type: StatusType.success,
              ),
            ),
            AppListTile(
              title: 'Current Capacity',
              subtitle: '18 / 32 passengers onboard (Moderate)',
              leading: const Icon(
                Icons.people_outline_rounded,
                color: AppColors.forestGreen,
              ),
              trailing: const Text(
                '56%',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            AppListTile(
              title: 'Next Scheduled Stop',
              subtitle: 'Science Complex Bus Bay • ETA: 4 mins',
              showDivider: false,
              leading: const Icon(
                Icons.pin_drop_outlined,
                color: AppColors.warning,
              ),
              trailing: const AppStatusBadge(
                label: 'On Time',
                type: StatusType.neutral,
              ),
            ),

            const SizedBox(height: AppDimensions.spacingXl),

            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cell_tower_rounded,
                    color: AppColors.primaryGreen,
                    size: AppDimensions.iconSizeMd,
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: Text(
                      'Phase 2 active: Driver shift controls and live telemetry broadcast UI will be implemented in subsequent phases.',
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.spacingXl),

            AppButton(
              label: 'Explore Shared Components & States',
              variant: AppButtonVariant.outlined,
              icon: Icons.widgets_outlined,
              onPressed: () => Get.toNamed(AppRoutes.navigationTest),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            AppButton(
              label: 'Sign Out & Return to Welcome',
              variant: AppButtonVariant.text,
              onPressed: authController.signOut,
            ),
          ],
        ),
      ),
    );
  }
}
