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

/// Temporary placeholder destination for the Student home experience.
/// Will be expanded in upcoming phases into live map tracking and shuttle schedules.
class StudentHomePlaceholder extends StatelessWidget {
  const StudentHomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Student Shuttle Hub'),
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
            // User header card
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
                    backgroundColor: AppColors.softMint,
                    child: Text(
                      user?.initials ?? 'AR',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.primaryGreen,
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
                              user?.name ?? 'Alex Rivera',
                              style: AppTextStyles.titleMedium,
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            const AppStatusBadge(
                              label: 'Active',
                              type: StatusType.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'alex.student@campusride.edu',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.department ?? 'Computer Science',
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

            Text('Upcoming Campus Shuttles', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppDimensions.spacingSm),

            AppListTile(
              title: 'Blue Line Shuttle',
              subtitle: 'Arriving at Student Union in 3 mins • 12 seats open',
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
              trailing: const AppStatusBadge(
                label: 'On Time',
                type: StatusType.success,
              ),
            ),
            AppListTile(
              title: 'Gold Express Line',
              subtitle: 'Arriving at Science Quad in 8 mins • On schedule',
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
              trailing: const AppStatusBadge(
                label: 'On Time',
                type: StatusType.success,
              ),
            ),
            AppListTile(
              title: 'North Dorm Connector',
              subtitle: 'Delayed 6 mins due to campus construction',
              showDivider: false,
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
              ),
              trailing: const AppStatusBadge(
                label: 'Delayed',
                type: StatusType.warning,
              ),
            ),

            const SizedBox(height: AppDimensions.spacingXl),

            // Placeholder notice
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
                    Icons.explore_outlined,
                    color: AppColors.primaryGreen,
                    size: AppDimensions.iconSizeMd,
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: Text(
                      'Phase 2 active: Full live student tracking and map views will connect here in Phase 3.',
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
