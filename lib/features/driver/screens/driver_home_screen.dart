import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/driver_duty_status.dart';
import 'package:campusride/features/driver/driver_controller.dart';

/// Main operational dashboard for campus shuttle operators.
class DriverHomeScreen extends GetView<DriverController> {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Driver Console'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign Out / Switch Role',
            onPressed: controller.signOut,
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.loadDriverData,
          color: AppColors.primaryGreen,
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // Driver identity and badge row
              _buildDriverHeader(),

              const SizedBox(height: AppDimensions.spacingLg),

              // Duty status toggle selector
              _buildDutyStatusCard(),

              const SizedBox(height: AppDimensions.spacingLg),

              // Assigned Vehicle & Route Card
              _buildVehicleRouteCard(),

              const SizedBox(height: AppDimensions.spacingLg),

              // Next Trip / Active Trip Preview Card
              _buildTripActionCard(),

              const SizedBox(height: AppDimensions.spacingXl),

              // Primary Action: Start or Continue Trip
              Obx(() {
                final trip = controller.activeTrip.value;
                final isNotStarted = trip?.isNotStarted ?? true;
                final isActive = trip?.isActive ?? false;

                return AppButton(
                  label: isNotStarted
                      ? 'Start Assigned Trip (08:00 AM)'
                      : isActive
                      ? 'Continue Active Trip in Progress'
                      : 'Trip Completed • View Summary',
                  icon: isNotStarted
                      ? Icons.play_arrow_rounded
                      : isActive
                      ? Icons.navigation_rounded
                      : Icons.check_circle_outline_rounded,
                  size: AppButtonSize.large,
                  onPressed: controller.goToActiveTrip,
                );
              }),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),

              // Service Notices Section
              const AppSectionHeader(
                title: 'Operational Advisories',
                padding: EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
              ),
              _buildServiceNotices(),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),

              // Quick Actions
              const AppSectionHeader(
                title: 'Quick Tools',
                padding: EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
              ),
              _buildQuickActions(),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriverHeader() {
    return Obx(() {
      final user = controller.currentUser;
      return Row(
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
                    Expanded(
                      child: Text(
                        user?.name ?? 'Marcus Vance',
                        style: AppTextStyles.headingSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    AppStatusBadge(
                      label: user?.identifier ?? 'DRV-401-B',
                      type: StatusType.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Senior Fleet Operator • Blue Line Shuttle',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildDutyStatusCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DUTY STATUS',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  letterSpacing: 0.5,
                ),
              ),
              Obx(
                () => AppStatusBadge(
                  label: controller.dutyStatus.value.label,
                  type: controller.dutyStatus.value.badgeType,
                  icon: controller.dutyStatus.value.icon,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Obx(
            () => Row(
              children: DriverDutyStatus.values.map((status) {
                final isSelected = controller.dutyStatus.value == status;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ChoiceChip(
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      label: Center(
                        child: Text(
                          status.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.textOnPrimary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.forestGreen,
                      backgroundColor: AppColors.background,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.forestGreen
                            : AppColors.border,
                      ),
                      onSelected: (_) => controller.setDutyStatus(status),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleRouteCard() {
    return Obx(() {
      final bus = controller.assignedVehicle.value;
      final route = controller.assignedRoute.value;

      return Container(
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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.forestGreen,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    color: AppColors.textOnPrimary,
                    size: AppDimensions.iconSizeMd,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bus?.busNumber ?? 'Bus #04',
                        style: AppTextStyles.titleMedium,
                      ),
                      Text(
                        'Plate: ${bus?.plateNumber ?? "CP-SH-404"} • ${bus?.modelYear ?? "Lion Electric"}',
                        style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const AppStatusBadge(
                  label: 'Beacon Ready',
                  type: StatusType.success,
                  icon: Icons.sensors_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            const Divider(color: AppColors.divider),
            const SizedBox(height: AppDimensions.spacingMd),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: _SummaryMetric(
                    label: 'Assigned Route',
                    value: route?.name ?? 'Blue Line Shuttle',
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Expanded(
                  flex: 3,
                  child: _SummaryMetric(
                    label: 'Total Stops',
                    value: '${route?.totalStops ?? 7} Stops',
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Expanded(
                  flex: 3,
                  child: _SummaryMetric(
                    label: 'Loop Time',
                    value: '${route?.estimatedLoopDurationMins ?? 32} Mins',
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTripActionCard() {
    return Obx(() {
      final trip = controller.activeTrip.value;

      return Container(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(
            color: trip?.isActive == true
                ? AppColors.primaryGreen
                : AppColors.border,
            width: trip?.isActive == true ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    trip?.tripNumber ?? 'Trip #04-AM (Run 2)',
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                AppStatusBadge(
                  label: trip?.status.label ?? 'Not Started',
                  type: trip?.status.badgeType ?? StatusType.neutral,
                  icon: trip?.status.icon,
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              'Scheduled Departure: ${trip?.startTimeScheduled ?? "08:00 AM"}',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Route: North Quad ⇄ South Campus Terminal • 7 stops',
              style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildServiceNotices() {
    return Column(
      children: [
        _NoticeTile(
          icon: Icons.warning_amber_rounded,
          color: AppColors.warning,
          title: 'University Blvd Lane Restriction',
          message:
              'Right transit lane blocked for utility trenching. Maintain 15 km/h near Science Quad.',
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        _NoticeTile(
          icon: Icons.speed_rounded,
          color: AppColors.primaryGreen,
          title: 'Pedestrian Priority Crossing',
          message:
              'Full stop required at Central Library Plaza crosswalk between classes.',
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _DriverQuickTile(
            icon: Icons.alt_route_rounded,
            label: 'Route & 7 Stops',
            onTap: controller.goToAssignedRoute,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Expanded(
          child: _DriverQuickTile(
            icon: Icons.report_problem_outlined,
            label: 'Report Road Issue',
            onTap: controller.goToReportIssue,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Expanded(
          child: _DriverQuickTile(
            icon: Icons.history_rounded,
            label: 'Trip Logs',
            onTap: controller.goToHistory,
          ),
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.labelSmall.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: AppDimensions.iconSizeMd),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverQuickTile extends StatelessWidget {
  const _DriverQuickTile({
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
          horizontal: AppDimensions.spacingSm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.forestGreen, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
