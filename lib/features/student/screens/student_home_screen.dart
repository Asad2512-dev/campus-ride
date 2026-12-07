import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Primary Student Dashboard featuring service status, next pickup, and track CTA.
class StudentHomeScreen extends GetView<StudentController> {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.loadStudentData,
          color: AppColors.primaryGreen,
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // Top Greeting & Avatar
              _buildHeader(context),

              const SizedBox(height: AppDimensions.spacingLg),

              // Compact Service Alert (if active)
              _buildServiceAlert(context),

              const SizedBox(height: AppDimensions.spacingLg),

              // Main Transit Status & Next Pickup Section
              _buildAssignedShuttleSection(context),

              const SizedBox(height: AppDimensions.spacingXl),

              // Prominent "Track Bus" Action
              AppButton(
                label: 'Track Bus #04 Live',
                icon: Icons.near_me_rounded,
                size: AppButtonSize.large,
                onPressed: controller.goToTrackTab,
              ),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),

              // Quick Access Hub
              const AppSectionHeader(
                title: 'Quick Access',
                padding: EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
              ),
              _buildQuickAccessGrid(context),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),

              // Concise Upcoming Trip Section
              AppSectionHeader(
                title: 'Today’s Commute',
                actionLabel: 'All Trips',
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
                onAction: controller.goToTripStatus,
              ),
              _buildUpcomingTripRow(context),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Obx(() {
      final user = controller.currentUser;
      final name = user?.name.split(' ').first ?? 'Alex';

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good morning, $name 👋',
                  style: AppTextStyles.headingMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingXs),
                    Expanded(
                      child: Text(
                        'All Shuttle Lines Operating Normally',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          GestureDetector(
            onTap: controller.goToProfileTab,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.softMint,
              child: Text(
                user?.initials ?? 'AR',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildServiceAlert(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingSm + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: AppDimensions.iconSizeSm,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Text(
              'Blue Line: Minor detour near Science Complex (+3m).',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: controller.goToNotificationsTab,
            child: Text(
              'Details',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignedShuttleSection(BuildContext context) {
    return Obx(() {
      final bus = controller.assignedBus.value;
      final route = controller.assignedRoute.value;
      final currentStop = route?.currentStop;

      return Container(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Line & Vehicle Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.forestGreen,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusSm,
                          ),
                        ),
                        child: const Icon(
                          Icons.directions_bus_rounded,
                          size: AppDimensions.iconSizeSm,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              route?.name ?? 'Blue Line Shuttle',
                              style: AppTextStyles.titleSmall.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              bus?.busNumber ?? 'Bus #04',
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
                const SizedBox(width: AppDimensions.spacingSm),
                GestureDetector(
                  onTap: controller.goToBusDetails,
                  child: const AppStatusBadge(
                    label: 'On Route',
                    type: StatusType.success,
                    icon: Icons.circle,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.spacingLg),
            const Divider(color: AppColors.divider),
            const SizedBox(height: AppDimensions.spacingMd),

            // Next Pickup Details
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEXT PICKUP STOP',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          letterSpacing: 0.5,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currentStop?.name ?? 'University Library Plaza',
                        style: AppTextStyles.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currentStop?.landmark ?? 'Central Clocktower Steps',
                        style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                // ETA Box
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingMd,
                    vertical: AppDimensions.spacingSm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '3 MIN',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '08:33 AM',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primaryGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.spacingMd),

            // Capacity indicator
            Row(
              children: [
                const Icon(
                  Icons.people_outline_rounded,
                  size: AppDimensions.iconSizeSm,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppDimensions.spacingXs),
                Expanded(
                  child: Text(
                    'Capacity: 18/36 onboard (50% full)',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildQuickAccessGrid(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            icon: Icons.alt_route_rounded,
            label: 'Route & Stops',
            onTap: controller.goToRouteStops,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.directions_bus_outlined,
            label: 'Bus Details',
            onTap: controller.goToBusDetails,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.history_edu_rounded,
            label: 'Trip Status',
            onTap: controller.goToTripStatus,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.support_agent_rounded,
            label: 'Help / File Ticket',
            onTap: controller.goToComplaints,
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingTripRow(BuildContext context) {
    return Obx(() {
      final activeTrip =
          controller.trips.firstWhereOrNull((t) => t.isActive) ??
          controller.trips.firstOrNull;

      if (activeTrip == null) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: AppDimensions.spacingMd),
          child: Text(
            'No trips scheduled for today.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        );
      }

      return InkWell(
        onTap: controller.goToTripStatus,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: const Icon(
                  Icons.navigation_rounded,
                  color: AppColors.primaryGreen,
                  size: AppDimensions.iconSizeMd,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${activeTrip.pickupStop} ➔ ${activeTrip.destinationStop}',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${activeTrip.routeName} • ${activeTrip.estimatedOrActualTime}',
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: AppDimensions.iconSizeMd,
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.spacingMd,
          horizontal: AppDimensions.spacingXs,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: AppDimensions.iconSizeLg,
              color: AppColors.forestGreen,
            ),
            const SizedBox(height: AppDimensions.spacingXs),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
