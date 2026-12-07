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

/// Temporary placeholder destination for the Admin / Dispatcher experience.
class AdminHomePlaceholder extends StatelessWidget {
  const AdminHomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Campus Dispatch Console'),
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
            // Admin profile card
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
                      user?.initials ?? 'CC',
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
                              user?.name ?? 'Dr. Clara Chen',
                              style: AppTextStyles.titleMedium,
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            const AppStatusBadge(
                              label: 'Admin',
                              type: StatusType.neutral,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ID: ${user?.identifier ?? "ADM-DIR-01"}',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.department ?? 'Transportation Services',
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

            Text(
              'Fleet Overview & Operations',
              style: AppTextStyles.titleMedium,
            ),
            const SizedBox(height: AppDimensions.spacingSm),

            AppListTile(
              title: 'Active Shuttles',
              subtitle: '11 in service • 2 in reserve • 1 scheduled service',
              leading: const Icon(
                Icons.directions_bus_rounded,
                color: AppColors.primaryGreen,
              ),
              trailing: const AppStatusBadge(
                label: 'Optimal',
                type: StatusType.success,
              ),
            ),
            AppListTile(
              title: 'Operating Lines',
              subtitle: 'Blue, Gold, Express, Dorm Loop, Science Shuttle',
              leading: const Icon(
                Icons.alt_route_rounded,
                color: AppColors.forestGreen,
              ),
              trailing: const Text(
                '5 Routes',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            AppListTile(
              title: 'Pending Driver Clearances',
              subtitle: '1 applicant awaiting credential audit',
              showDivider: false,
              leading: const Icon(
                Icons.verified_user_outlined,
                color: AppColors.warning,
              ),
              trailing: const AppStatusBadge(
                label: '1 Action',
                type: StatusType.warning,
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
                    Icons.admin_panel_settings_outlined,
                    color: AppColors.primaryGreen,
                    size: AppDimensions.iconSizeMd,
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: Text(
                      'Phase 2 active: Fleet management, dispatch controls, and administrative tables will be developed in later phases.',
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
