import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Screen hosting Administrator session credentials, operational dispatch
/// preferences, and demo role switching.
class AdminProfileMenuScreen extends GetView<AdminController> {
  const AdminProfileMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Administrator Profile')),
      body: SafeArea(
        child: Obx(() {
          final user = controller.currentUser;

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // Admin Profile Card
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
                      radius: 28,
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
                              Flexible(
                                child: Text(
                                  user?.name ?? 'Dr. Clara Chen',
                                  style: AppTextStyles.titleMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.spacingSm),
                              const AppStatusBadge(
                                label: 'Super Admin',
                                type: StatusType.neutral,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? 'clara.admin@campusride.edu',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            'ID: ${user?.identifier ?? "ADM-001"} • Campus Transit',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              // System Diagnostics & Operational Telemetry
              const AppSectionHeader(
                title: 'Dispatch Console Settings',
                padding: EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingSm,
                ),
              ),

              _buildSettingsCard(),

              const SizedBox(height: AppDimensions.spacingXl),

              // Sign Out / Switch Role Button
              AppButton(
                label: 'Sign Out / Switch Demo Role',
                icon: Icons.logout_rounded,
                variant: AppButtonVariant.outlined,
                size: AppButtonSize.large,
                onPressed: controller.signOut,
              ),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildSettingRow(
            icon: Icons.satellite_alt_outlined,
            title: 'Simulated GPS Ping Interval',
            value: '1.0s (1 Hz Standard)',
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildSettingRow(
            icon: Icons.cloud_done_outlined,
            title: 'Mock Telemetry Backend',
            value: 'In-Memory Local Engine',
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildSettingRow(
            icon: Icons.security_rounded,
            title: 'Access Boundary Protocol',
            value: 'Strict Role-Based Guard',
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildSettingRow(
            icon: Icons.info_outline_rounded,
            title: 'Prototype Version',
            value: 'v1.4.0 Phase 5 Build',
          ),
        ],
      ),
    );
  }

  Widget _buildSettingRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.forestGreen),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
