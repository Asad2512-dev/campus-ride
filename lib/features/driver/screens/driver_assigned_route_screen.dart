import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/features/driver/driver_controller.dart';

/// Screen displaying the driver's assigned transit route, full ordered stop sequence,
/// planned arrival times, trip schedule, and vehicle assignments.
class DriverAssignedRouteScreen extends GetView<DriverController> {
  const DriverAssignedRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Assigned Route'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Route Sequence',
            onPressed: controller.loadDriverData,
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Loading assigned route data...');
          }

          final route = controller.assignedRoute.value;
          final vehicle = controller.assignedVehicle.value;
          final activeTrip = controller.activeTrip.value;

          if (route == null) {
            return const AppEmptyState(
              title: 'No Route Assigned',
              message:
                  'There is currently no assigned transit route for your vehicle shift. Contact campus dispatch.',
              icon: Icons.alt_route_rounded,
            );
          }

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // Route banner header
              _buildRouteHeader(route),

              const SizedBox(height: AppDimensions.spacingLg),

              // Bus & Vehicle Information card
              if (vehicle != null) _buildVehicleCard(vehicle),

              const SizedBox(height: AppDimensions.spacingLg),

              // Trip Schedule Metrics
              _buildScheduleCard(route),

              const SizedBox(height: AppDimensions.spacingXl),

              // Active Trip Banner CTA
              if (activeTrip != null) _buildActiveTripCTA(activeTrip),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),

              // Section Header: Ordered Stops Timeline
              AppSectionHeader(
                title: 'Stops & Planned Arrivals',
                actionLabel: '${route.stops.length} STOPS',
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
              ),

              // Vertical timeline of stops
              ...List.generate(route.stops.length, (index) {
                final stop = route.stops[index];
                final isFirst = index == 0;
                final isLast = index == route.stops.length - 1;

                // Sync with active trip current stop index if available
                final isCurrentStop = activeTrip != null
                    ? index == activeTrip.currentStopIndex
                    : stop.isCurrent;
                final isCompletedStop = activeTrip != null
                    ? index < activeTrip.currentStopIndex
                    : stop.isCompleted;

                return _DriverStopTimelineItem(
                  stop: stop,
                  isFirst: isFirst,
                  isLast: isLast,
                  isCurrent: isCurrentStop,
                  isCompleted: isCompletedStop,
                  stepNumber: index + 1,
                );
              }),

              const SizedBox(height: AppDimensions.spacingXl),

              // Bottom Action Button
              AppButton(
                label: activeTrip?.isActive == true
                    ? 'Open Active Trip Navigation'
                    : 'Proceed to Active Trip',
                icon: Icons.navigation_rounded,
                size: AppButtonSize.large,
                onPressed: () {
                  Get.back();
                  controller.goToActiveTrip();
                },
              ),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildRouteHeader(RouteModel route) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  route.identifier,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.forestGreen,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const AppStatusBadge(
                label: 'Assigned Today',
                type: StatusType.success,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          Text(
            route.name,
            style: AppTextStyles.headingSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          Text(
            route.description,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(BusModel vehicle) {
    final vehicleTitle = vehicle.busNumber.startsWith('Bus')
        ? '${vehicle.busNumber} • ${vehicle.modelYear}'
        : 'Bus #${vehicle.busNumber} • ${vehicle.modelYear}';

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                decoration: BoxDecoration(
                  color: AppColors.forestGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  color: AppColors.forestGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicleTitle,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Plate ${vehicle.plateNumber} • ${vehicle.capacityTotal} Seats',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              AppStatusBadge(
                label: vehicle.status.label,
                type: StatusType.success,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(RouteModel route) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildScheduleItem(
            icon: Icons.schedule_rounded,
            label: 'Loop Duration',
            value: '${route.estimatedLoopDurationMins} Mins',
          ),
          Container(height: 36, width: 1, color: AppColors.divider),
          _buildScheduleItem(
            icon: Icons.place_outlined,
            label: 'Total Distance',
            value: '${route.totalDistanceKm} km',
          ),
          Container(height: 36, width: 1, color: AppColors.divider),
          _buildScheduleItem(
            icon: Icons.access_time_rounded,
            label: 'Schedule',
            value: route.operatingHours.split('–').first.trim(),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveTripCTA(dynamic activeTrip) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: AppColors.primaryGreen.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            activeTrip.isActive
                ? Icons.play_circle_fill_rounded
                : Icons.schedule_rounded,
            color: AppColors.forestGreen,
            size: 24,
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeTrip.isActive
                      ? 'Active Trip in Progress'
                      : 'Trip Scheduled',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestGreen,
                  ),
                ),
                Text(
                  activeTrip.isActive
                      ? 'Current Stop #${activeTrip.currentStopIndex + 1} of ${activeTrip.totalStops}'
                      : 'Scheduled departure at ${activeTrip.startTimeScheduled}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppStatusBadge(
            label: activeTrip.status.label,
            type: activeTrip.status.badgeType,
          ),
        ],
      ),
    );
  }
}

class _DriverStopTimelineItem extends StatelessWidget {
  const _DriverStopTimelineItem({
    required this.stop,
    required this.isFirst,
    required this.isLast,
    required this.isCurrent,
    required this.isCompleted,
    required this.stepNumber,
  });

  final StopModel stop;
  final bool isFirst;
  final bool isLast;
  final bool isCurrent;
  final bool isCompleted;
  final int stepNumber;

  @override
  Widget build(BuildContext context) {
    final nodeColor = isCurrent
        ? AppColors.primaryGreen
        : isCompleted
        ? AppColors.forestGreen
        : AppColors.border;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vertical timeline spine
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 14,
                  color: isFirst
                      ? Colors.transparent
                      : (isCompleted || isCurrent)
                      ? AppColors.forestGreen
                      : AppColors.border,
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.softMint
                        : isCompleted
                        ? AppColors.forestGreen
                        : AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: nodeColor,
                      width: isCurrent ? 2.5 : 1.5,
                    ),
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Colors.white,
                          )
                        : Text(
                            '$stepNumber',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isCurrent
                                  ? AppColors.forestGreen
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast
                        ? Colors.transparent
                        : isCompleted
                        ? AppColors.forestGreen
                        : AppColors.border,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: AppDimensions.spacingMd),

          // Stop description and timing
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingLg),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? AppColors.softMint.withValues(alpha: 0.3)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.primaryGreen
                        : AppColors.border,
                    width: isCurrent ? 1.5 : 1.0,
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
                            stop.name,
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: isCurrent
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCurrent)
                          const AppStatusBadge(
                            label: 'Next Stop',
                            type: StatusType.warning,
                          )
                        else if (isCompleted)
                          const AppStatusBadge(
                            label: 'Departed',
                            type: StatusType.neutral,
                          )
                        else
                          Text(
                            stop.scheduledTime,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    if (stop.landmark.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        stop.landmark,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Sched: ${stop.scheduledTime}',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingMd),
                        const Icon(
                          Icons.people_alt_outlined,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Avg ${stop.passengerCount} boardings',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
