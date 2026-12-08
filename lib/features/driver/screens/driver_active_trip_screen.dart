import 'package:campusride/features/driver/screens/driver_attendance_panel.dart';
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
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/features/driver/driver_controller.dart';

/// Active Trip Driver Console.
///
/// Features simulated GPS broadcasting status, map canvas with route markers,
/// ordered stop progressor, deterministic state machine (Not Started -> Active -> Completed),
/// and inline non-modal trip end confirmation.
class DriverActiveTripScreen extends GetView<DriverController> {
  const DriverActiveTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Active Trip Console'),
        actions: [
          IconButton(
            icon: const Icon(Icons.report_problem_outlined),
            tooltip: 'Report Route Issue',
            onPressed: controller.goToReportIssue,
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Loading active trip console...');
          }

          final trip = controller.activeTrip.value;
          final route = controller.assignedRoute.value;
          final vehicle = controller.assignedVehicle.value;

          if (trip == null) {
            return const AppEmptyState(
              title: 'No Active Trip',
              message: 'No active or scheduled trip assigned for today.',
              icon: Icons.directions_bus_rounded,
            );
          }

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // 1. Prototype Simulation Notice
              _buildSimulatedGpsNotice(),

              const SizedBox(height: AppDimensions.spacingMd),

              // 2. Prominent GPS-Sharing Status Indicator
              _buildGpsSharingStatusBar(trip),

              const SizedBox(height: AppDimensions.spacingLg),

              // 3. Trip Status & Assigned Vehicle Header
              _buildTripSummaryCard(trip, vehicle),

              const SizedBox(height: AppDimensions.spacingLg),

              // 4. Map-like Visual Placeholder
              _buildMapVisualPlaceholder(trip),

              const SizedBox(height: AppDimensions.spacingLg),

              // 5. Trip Metrics & Telemetry Bar
              _buildTelemetryMetricsBar(trip),

              const SizedBox(height: AppDimensions.spacingXl),

              // 6. Primary State Machine Transition Action
              _buildTripStateAction(trip),
              const SizedBox(height: 16),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),

              // 7. Route Stops Progression
              AppSectionHeader(
                title: 'Route Progression',
                actionLabel:
                    'STOP ${trip.currentStopIndex + 1} OF ${trip.totalStops}',
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
              ),

              if (route != null) _buildStopProgressionList(route.stops, trip),
              const DriverAttendancePanel(),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }

  /// Explicit notice explaining simulated GPS in this prototype
  Widget _buildSimulatedGpsNotice() {
    return Container(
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
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Text(
              'Simulated Telemetry • No Real GPS or Background Permissions Required',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Prominent GPS Sharing Status Indicator
  Widget _buildGpsSharingStatusBar(DriverTripModel trip) {
    final isActive = trip.isActive;
    final isCompleted = trip.isCompleted;

    final bgColor = isActive
        ? AppColors.primaryGreen.withValues(alpha: 0.12)
        : isCompleted
        ? AppColors.surface
        : AppColors.surface;

    final borderColor = isActive
        ? AppColors.primaryGreen
        : isCompleted
        ? AppColors.border
        : AppColors.border;

    final iconColor = isActive
        ? AppColors.forestGreen
        : isCompleted
        ? AppColors.textSecondary
        : AppColors.textSecondary;

    final statusTitle = isActive
        ? 'GPS Broadcasting Live (Simulated)'
        : isCompleted
        ? 'GPS Broadcast Concluded'
        : 'GPS Broadcast Standby';

    final statusSubtitle = isActive
        ? 'Telemetry ping: ${controller.lastGpsPing.value} • 1 Hz Rate'
        : isCompleted
        ? 'Trip archived at ${trip.endTimeActual ?? "11:45 AM"}'
        : 'Broadcasting starts automatically upon departure';

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: borderColor, width: isActive ? 1.5 : 1.0),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primaryGreen.withValues(alpha: 0.25)
                  : AppColors.divider,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                isActive
                    ? Icons.sensors_rounded
                    : isCompleted
                    ? Icons.sensors_off_rounded
                    : Icons.satellite_alt_outlined,
                color: iconColor,
                size: 20,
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
                        statusTitle,
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isActive
                              ? AppColors.forestGreen
                              : AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isActive) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  statusSubtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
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

  /// Assigned bus, route, and trip status header
  Widget _buildTripSummaryCard(DriverTripModel trip, dynamic vehicle) {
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trip ${trip.tripNumber} • ${trip.routeName}',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Vehicle #${trip.busNumber} (${trip.plateNumber})',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AppStatusBadge(
                label: trip.status.label,
                type: trip.status.badgeType,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Map-like visual placeholder representing bus location on the route
  Widget _buildMapVisualPlaceholder(DriverTripModel trip) {
    return Container(
      height: 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.mapPlaceholder,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          // Simulated campus terrain and route custom painter
          Positioned.fill(
            child: CustomPaint(
              painter: _DriverMapCanvas(
                currentStopIndex: trip.currentStopIndex,
                totalStops: trip.totalStops,
                isActive: trip.isActive,
              ),
            ),
          ),

          // Top status pill overlay
          Positioned(
            top: AppDimensions.spacingSm,
            left: AppDimensions.spacingSm,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 14,
                    color: trip.isActive
                        ? AppColors.primaryGreen
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    trip.isActive
                        ? 'Simulated: 37.4275° N, 122.1697° W'
                        : 'Simulated Depot Coordinates',
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Speed & Heading overlay
          Positioned(
            bottom: AppDimensions.spacingSm,
            right: AppDimensions.spacingSm,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                trip.isActive ? '28 km/h • Bearing 142° SE' : '0 km/h • Parked',
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Metrics row: Elapsed duration, passengers, current speed
  Widget _buildTelemetryMetricsBar(DriverTripModel trip) {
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMetricColumn(
            label: 'Elapsed Time',
            value: trip.isActive
                ? '${controller.elapsedMinutes.value} mins'
                : trip.isCompleted
                ? '32 mins'
                : '0 mins',
            icon: Icons.timer_outlined,
          ),
          Container(height: 32, width: 1, color: AppColors.divider),
          _buildMetricColumn(
            label: 'Stops Covered',
            value: '${trip.currentStopIndex} / ${trip.totalStops}',
            icon: Icons.pin_drop_outlined,
          ),
          Container(height: 32, width: 1, color: AppColors.divider),
          _buildMetricColumn(
            label: 'Pax Onboard',
            value: '${trip.passengersBoarded}',
            icon: Icons.people_outline_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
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

  /// State Machine Transitions & Actions
  Widget _buildTripStateAction(DriverTripModel trip) {
    if (trip.isNotStarted) {
      return Column(
        children: [
          AppButton(
            label: 'Start Scheduled Trip',
            icon: Icons.play_arrow_rounded,
            size: AppButtonSize.large,
            isLoading: controller.isTripActionLoading.value,
            onPressed: controller.startTrip,
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            'Starting broadcasting triggers live telemetry to student maps.',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    if (trip.isActive) {
      if (controller.isEndingTripConfirm.value) {
        // Inline Non-Modal Confirmation Pattern
        return Container(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.errorLight,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(
              color: AppColors.error.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.error,
                    size: 22,
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Text(
                    'Confirm Ending Trip?',
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                'This will terminate the live telemetry broadcast and archive the completed run to your trip history.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Cancel',
                      variant: AppButtonVariant.outlined,
                      size: AppButtonSize.medium,
                      onPressed: controller.cancelEndTrip,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: AppButton(
                      label: 'Yes, End Trip',
                      variant: AppButtonVariant.destructive,
                      size: AppButtonSize.medium,
                      isLoading: controller.isTripActionLoading.value,
                      onPressed: controller.confirmEndTrip,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }

      // Normal Active Controls
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppButton(
                  label: 'Advance to Next Stop',
                  icon: Icons.fast_forward_rounded,
                  size: AppButtonSize.large,
                  onPressed: controller.advanceToNextStop,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                flex: 1,
                child: AppButton(
                  label: 'End Trip',
                  icon: Icons.stop_rounded,
                  variant: AppButtonVariant.destructive,
                  size: AppButtonSize.large,
                  onPressed: controller.showEndTripConfirmation,
                ),
              ),
            ],
          ),
        ],
      );
    }

    // Completed State
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: AppColors.primaryGreen.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.forestGreen,
                size: 24,
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trip Completed & Archived',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.forestGreen,
                      ),
                    ),
                    Text(
                      'All stops completed. Run saved to trip history log.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppButton(
            label: 'Reset Shift Demo (Run Again)',
            icon: Icons.restart_alt_rounded,
            variant: AppButtonVariant.outlined,
            size: AppButtonSize.medium,
            isLoading: controller.isTripActionLoading.value,
            onPressed: controller.resetTripForDemo,
          ),
        ],
      ),
    );
  }

  /// Ordered stop progression with current/next stop highlighted
  Widget _buildStopProgressionList(
    List<StopModel> stops,
    DriverTripModel trip,
  ) {
    return Column(
      children: List.generate(stops.length, (index) {
        final stop = stops[index];
        final isCurrent = index == trip.currentStopIndex;
        final isPassed = index < trip.currentStopIndex;

        return Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          decoration: BoxDecoration(
            color: isCurrent
                ? AppColors.softMint.withValues(alpha: 0.45)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: isCurrent ? AppColors.primaryGreen : AppColors.border,
              width: isCurrent ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              // Step node number or checkmark
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isPassed
                      ? AppColors.forestGreen
                      : isCurrent
                      ? AppColors.primaryGreen
                      : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isPassed
                        ? AppColors.forestGreen
                        : isCurrent
                        ? AppColors.primaryGreen
                        : AppColors.border,
                  ),
                ),
                child: Center(
                  child: isPassed
                      ? const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        )
                      : Text(
                          '${index + 1}',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isCurrent
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: isCurrent
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Sched: ${stop.scheduledTime} • ${stop.landmark.isNotEmpty ? stop.landmark : "Regular Stop"}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isCurrent)
                const AppStatusBadge(
                  label: 'Approaching',
                  type: StatusType.warning,
                )
              else if (isPassed)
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
        );
      }),
    );
  }
}

/// Simulated Campus Map Painter for Driver Active Trip
class _DriverMapCanvas extends CustomPainter {
  const _DriverMapCanvas({
    required this.currentStopIndex,
    required this.totalStops,
    required this.isActive,
  });

  final int currentStopIndex;
  final int totalStops;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Terrain Grid
    final gridPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.04)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 2. Road geometry path
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final routePath = Path()
      ..moveTo(size.width * 0.12, size.height * 0.75)
      ..lineTo(size.width * 0.28, size.height * 0.45)
      ..lineTo(size.width * 0.58, size.height * 0.50)
      ..lineTo(size.width * 0.85, size.height * 0.25);

    canvas.drawPath(routePath, roadPaint);

    // 3. Transit Route Accent Line
    final transitLinePaint = Paint()
      ..color = AppColors.primaryGreen.withValues(alpha: 0.85)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(routePath, transitLinePaint);

    // 4. Draw Waypoints / Stops
    final stopPoints = [
      Offset(size.width * 0.12, size.height * 0.75),
      Offset(size.width * 0.28, size.height * 0.45),
      Offset(size.width * 0.58, size.height * 0.50),
      Offset(size.width * 0.85, size.height * 0.25),
    ];

    for (int i = 0; i < stopPoints.length; i++) {
      final isCompleted = i < currentStopIndex;
      final isCurrent = i == currentStopIndex;

      final nodePaint = Paint()
        ..color = isCurrent
            ? AppColors.primaryGreen
            : isCompleted
            ? AppColors.forestGreen
            : Colors.white;

      final borderPaint = Paint()
        ..color = isCurrent
            ? AppColors.forestGreen
            : isCompleted
            ? AppColors.forestGreen
            : AppColors.border
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      canvas.drawCircle(stopPoints[i], 7, nodePaint);
      canvas.drawCircle(stopPoints[i], 7, borderPaint);
    }

    // 5. Draw Bus Marker along the route
    final busPositionIndex = currentStopIndex.clamp(0, stopPoints.length - 1);
    final busOffset = stopPoints[busPositionIndex];

    // Bus halo pulse if active
    if (isActive) {
      final pulsePaint = Paint()
        ..color = AppColors.primaryGreen.withValues(alpha: 0.25)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(busOffset, 20, pulsePaint);
    }

    final busBgPaint = Paint()
      ..color = AppColors.forestGreen
      ..style = PaintingStyle.fill;
    canvas.drawCircle(busOffset, 12, busBgPaint);

    // Mini center core
    final corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(busOffset, 4, corePaint);
  }

  @override
  bool shouldRepaint(covariant _DriverMapCanvas oldDelegate) {
    return oldDelegate.currentStopIndex != currentStopIndex ||
        oldDelegate.isActive != isActive;
  }
}
