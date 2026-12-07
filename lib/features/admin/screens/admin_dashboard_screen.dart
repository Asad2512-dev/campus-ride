import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Screen 1: Mobile-first operational dashboard overview for Campus Transit Dispatchers.
class AdminDashboardScreen extends GetView<AdminController> {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Campus Operations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Operations Data',
            onPressed: controller.loadAdminData,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign Out / Switch Demo',
            onPressed: controller.signOut,
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Loading operational telemetry...');
          }

          final user = controller.currentUser;

          return RefreshIndicator(
            onRefresh: controller.loadAdminData,
            color: AppColors.primaryGreen,
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pagePaddingH,
                vertical: AppDimensions.spacingMd,
              ),
              children: [
                // Dispatcher identity row
                _buildDispatcherHeader(user),

                const SizedBox(height: AppDimensions.spacingLg),

                // Active Service Alert Notice
                _buildServiceAlertNotice(),

                const SizedBox(height: AppDimensions.spacingLg),

                // Core Statistics Grid / Metric Row
                _buildMetricsOverview(),

                const SizedBox(height: AppDimensions.spacingXl),

                // Quick Action Dispatch Tiles
                const AppSectionHeader(
                  title: 'Operational Shortcuts',
                  padding: EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingSm,
                  ),
                ),
                _buildQuickActionButtons(),

                const SizedBox(height: AppDimensions.spacingXl),
                const Divider(color: AppColors.divider),

                // Fleet Service Status Section
                AppSectionHeader(
                  title: 'Fleet Service Status',
                  actionLabel: 'VIEW ALL',
                  onAction: controller.goToBuses,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingMd,
                  ),
                ),
                _buildFleetStatusBreakdown(),

                const SizedBox(height: AppDimensions.spacingXl),
                const Divider(color: AppColors.divider),

                // Recent Operational Activity Feed
                const AppSectionHeader(
                  title: 'Recent Dispatch Activity',
                  padding: EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingMd,
                  ),
                ),
                _buildRecentActivityStream(),

                const SizedBox(height: AppDimensions.spacing3xl),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDispatcherHeader(dynamic user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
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
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppDimensions.spacingSm,
                runSpacing: 2,
                children: [
                  Text(
                    user?.name ?? 'Dr. Clara Chen',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const AppStatusBadge(
                    label: 'Dispatcher Active',
                    type: StatusType.success,
                  ),
                ],
              ),
              Text(
                user?.department.isNotEmpty == true
                    ? user!.department
                    : 'Campus Transportation Services',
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
  }

  Widget _buildServiceAlertNotice() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Transit Advisory • Lane Restriction Active',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Utility trenching on University Blvd near Science Quad. Shuttle speed capped at 15 km/h.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsOverview() {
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
              Expanded(
                child: _buildMetricItem(
                  icon: Icons.directions_bus_rounded,
                  label: 'Active Fleet',
                  value:
                      '${controller.activeBusesCount} / ${controller.totalBusesCount}',
                  sublabel: 'Buses en route',
                ),
              ),
              Container(height: 48, width: 1, color: AppColors.divider),
              Expanded(
                child: _buildMetricItem(
                  icon: Icons.navigation_rounded,
                  label: 'Active Runs',
                  value: '${controller.activeTripsCount}',
                  sublabel: 'Shuttle loops live',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  icon: Icons.school_rounded,
                  label: 'Students',
                  value: '${controller.registeredStudentsCount}',
                  sublabel: 'Registered passes',
                ),
              ),
              Container(height: 48, width: 1, color: AppColors.divider),
              Expanded(
                child: _buildMetricItem(
                  icon: Icons.badge_rounded,
                  label: 'Operators',
                  value: '${controller.registeredDriversCount}',
                  sublabel: 'Verified drivers',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required String label,
    required String value,
    required String sublabel,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primaryGreen),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.headingMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            sublabel,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildActionTile(
            icon: Icons.add_circle_outline_rounded,
            label: 'Add Bus',
            onTap: () => controller.goToBusForm(),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Expanded(
          child: _buildActionTile(
            icon: Icons.alt_route_rounded,
            label: 'Routes',
            onTap: controller.goToRoutes,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Expanded(
          child: _buildActionTile(
            icon: Icons.sync_alt_rounded,
            label: 'Assignments',
            onTap: controller.goToAssignments,
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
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
            Icon(icon, color: AppColors.forestGreen, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFleetStatusBreakdown() {
    final buses = controller.buses;

    return Column(
      children: buses.take(4).map((bus) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  size: 16,
                  color: AppColors.forestGreen,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bus.busNumber} • ${bus.assignedRouteName}',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Driver: ${bus.driverName} • ${bus.currentLocationDescription}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              AppStatusBadge(
                label: bus.status.label,
                type: bus.status.badgeType,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecentActivityStream() {
    final logs = controller.activityLogs;

    if (logs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        alignment: Alignment.center,
        child: Text(
          'No dispatch events recorded for this session.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Column(
      children: logs.take(5).map((log) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 6),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Text(
                  log,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
