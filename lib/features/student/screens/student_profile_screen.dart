import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_list_tile.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Screen displaying the student's academic credentials, transit route, and settings.
class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final StudentController controller = Get.find<StudentController>();
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(
      text: controller.studentPhone.value,
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign Out',
            onPressed: controller.signOut,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.spacingLg,
          ),
          children: [
            // Student Identity Header
            _buildProfileCard(),

            const SizedBox(height: AppDimensions.spacingXl),

            // Academic & Transit Credentials
            const AppSectionHeader(
              title: 'Transit Credentials',
              padding: EdgeInsets.symmetric(vertical: AppDimensions.spacingSm),
            ),
            _buildCredentialsList(),

            const SizedBox(height: AppDimensions.spacingXl),

            // Notification & App Settings
            const AppSectionHeader(
              title: 'Preferences & Alerts',
              padding: EdgeInsets.symmetric(vertical: AppDimensions.spacingSm),
            ),
            _buildSettingsList(),

            const SizedBox(height: AppDimensions.spacingXl),
            const Divider(color: AppColors.divider),
            const SizedBox(height: AppDimensions.spacingLg),

            // Prototype Navigation Utilities
            AppButton(
              label: 'Explore Shared Design Tokens',
              variant: AppButtonVariant.outlined,
              icon: Icons.palette_outlined,
              onPressed: () => Get.toNamed(AppRoutes.navigationTest),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            AppButton(
              label: 'Sign Out / Switch Demo Role',
              variant: AppButtonVariant.destructive,
              icon: Icons.logout_rounded,
              onPressed: controller.signOut,
            ),

            const SizedBox(height: AppDimensions.spacing3xl),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Obx(() {
      final user = controller.currentUser;
      return Container(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.softMint,
              child: Text(
                user?.initials ?? 'AR',
                style: AppTextStyles.headingLarge.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              user?.name ?? 'Alex Rivera',
              style: AppTextStyles.headingSmall,
            ),
            const SizedBox(height: 2),
            Text(
              user?.email ?? 'alex.student@campusride.edu',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppStatusBadge(
                  label: user?.identifier ?? 'STU-2026-891',
                  type: StatusType.neutral,
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                const AppStatusBadge(
                  label: 'Verified Student',
                  type: StatusType.success,
                  icon: Icons.verified_rounded,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildCredentialsList() {
    return Obx(() {
      final user = controller.currentUser;
      final route = controller.assignedRoute.value;
      final isEditing = controller.isEditingProfile.value;

      return Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            AppListTile(
              title: 'Academic Department',
              subtitle: user?.department ?? 'Undergraduate • Computer Science',
              leading: const Icon(
                Icons.school_outlined,
                color: AppColors.primaryGreen,
              ),
            ),
            AppListTile(
              title: 'Assigned Shuttle Route',
              subtitle: route?.name ?? 'Blue Line Shuttle (Line BL-01)',
              leading: const Icon(
                Icons.alt_route_rounded,
                color: AppColors.primaryGreen,
              ),
            ),
            AppListTile(
              title: 'Default Stop',
              subtitle: 'University Library Plaza (Clocktower Bay)',
              leading: const Icon(
                Icons.pin_drop_outlined,
                color: AppColors.primaryGreen,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pagePaddingH,
                vertical: AppDimensions.spacingMd,
              ),
              child: isEditing
                  ? Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _phoneController,
                            label: 'Contact Phone',
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingSm),
                        IconButton(
                          icon: const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryGreen,
                          ),
                          onPressed: () => controller.updatePhone(
                            _phoneController.text.trim(),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.phone_outlined,
                              color: AppColors.primaryGreen,
                              size: AppDimensions.iconSizeMd,
                            ),
                            const SizedBox(width: AppDimensions.spacingMd),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Contact Phone',
                                  style: AppTextStyles.bodyMedium,
                                ),
                                Text(
                                  controller.studentPhone.value,
                                  style: AppTextStyles.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: controller.toggleEditProfile,
                          child: Text(
                            'Edit',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primaryGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSettingsList() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Obx(
            () => SwitchListTile.adaptive(
              value: controller.notifyArrivals.value,
              activeTrackColor: AppColors.primaryGreen,
              title: Text(
                'Shuttle Arrival Alarms',
                style: AppTextStyles.bodyMedium,
              ),
              subtitle: Text(
                'Notify 3 minutes before bus arrives at your stop',
                style: AppTextStyles.bodySmall,
              ),
              onChanged: (val) => controller.notifyArrivals.value = val,
            ),
          ),
          const Divider(height: 1),
          Obx(
            () => SwitchListTile.adaptive(
              value: controller.notifyDelays.value,
              activeTrackColor: AppColors.primaryGreen,
              title: Text(
                'Route Delay Advisories',
                style: AppTextStyles.bodyMedium,
              ),
              subtitle: Text(
                'Alerts for route detours and weather disruptions',
                style: AppTextStyles.bodySmall,
              ),
              onChanged: (val) => controller.notifyDelays.value = val,
            ),
          ),
          const Divider(height: 1),
          Obx(
            () => SwitchListTile.adaptive(
              value: controller.smsAlerts.value,
              activeTrackColor: AppColors.primaryGreen,
              title: Text(
                'SMS Backup Notifications',
                style: AppTextStyles.bodyMedium,
              ),
              subtitle: Text(
                'Send critical service cancellations via SMS',
                style: AppTextStyles.bodySmall,
              ),
              onChanged: (val) => controller.smsAlerts.value = val,
            ),
          ),
        ],
      ),
    );
  }
}
