import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/trip_model.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Screen detailing student commutes across active, scheduled, and past trips.
class TripStatusScreen extends GetView<StudentController> {
  const TripStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Trip Status')),
      body: SafeArea(
        child: Obx(() {
          final trips = controller.trips;

          if (trips.isEmpty) {
            return AppEmptyState(
              icon: Icons.event_busy_rounded,
              title: 'No Trips Found',
              message: 'You have no scheduled or past trips for this term.',
              actionLabel: 'Refresh Trips',
              onAction: controller.loadStudentData,
            );
          }

          final activeTrip = trips.firstWhereOrNull((t) => t.isActive);
          final upcomingTrips = trips.where((t) => t.isUpcoming).toList();
          final completedTrips = trips.where((t) => t.isCompleted).toList();

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingLg,
            ),
            children: [
              // Active Trip Section
              if (activeTrip != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ACTIVE TRIP',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const AppStatusBadge(
                      label: 'In Transit',
                      type: StatusType.success,
                      icon: Icons.navigation_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                _ActiveTripCard(
                  trip: activeTrip,
                  onTrack: () {
                    Get.back();
                    controller.goToTrackTab();
                  },
                ),
                const SizedBox(height: AppDimensions.spacingXl),
                const Divider(color: AppColors.divider),
              ],

              // Upcoming Trips Section
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                'UPCOMING SCHEDULED TRIPS',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              if (upcomingTrips.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingMd,
                  ),
                  child: Text(
                    'No additional trips scheduled for today.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                ...upcomingTrips.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppDimensions.spacingMd,
                    ),
                    child: _ScheduledTripCard(trip: t),
                  ),
                ),

              const SizedBox(height: AppDimensions.spacingLg),
              const Divider(color: AppColors.divider),
              const SizedBox(height: AppDimensions.spacingMd),

              // Completed Trips Section
              Text(
                'COMPLETED TODAY',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              ...completedTrips.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppDimensions.spacingMd,
                  ),
                  child: _CompletedTripCard(trip: t),
                ),
              ),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }
}

class _ActiveTripCard extends StatelessWidget {
  const _ActiveTripCard({required this.trip, required this.onTrack});

  final TripModel trip;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.primaryGreen, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    Text(trip.routeName, style: AppTextStyles.titleMedium),
                    Text(
                      '${trip.busNumber} • Driver: ${trip.driverName}',
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          _TripRouteStopsView(
            pickup: trip.pickupStop,
            destination: trip.destinationStop,
            platform: trip.platformOrBay,
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SCHEDULED TIME',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    trip.scheduledDeparture,
                    style: AppTextStyles.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingMd,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: Text(
                    trip.estimatedOrActualTime,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          AppButton(
            label: 'Track This Trip on Map',
            icon: Icons.near_me_rounded,
            onPressed: onTrack,
          ),
        ],
      ),
    );
  }
}

class _ScheduledTripCard extends StatelessWidget {
  const _ScheduledTripCard({required this.trip});

  final TripModel trip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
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
              Expanded(
                child: Text(
                  trip.routeName,
                  style: AppTextStyles.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              AppStatusBadge(
                label: 'Scheduled ${trip.scheduledDeparture}',
                type: StatusType.neutral,
                icon: Icons.event_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          _TripRouteStopsView(
            pickup: trip.pickupStop,
            destination: trip.destinationStop,
            platform: trip.platformOrBay,
          ),
        ],
      ),
    );
  }
}

class _CompletedTripCard extends StatelessWidget {
  const _CompletedTripCard({required this.trip});

  final TripModel trip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.successLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 18,
              color: AppColors.primaryGreen,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${trip.pickupStop} ➔ ${trip.destinationStop}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  trip.estimatedOrActualTime,
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          const AppStatusBadge(label: 'Arrived', type: StatusType.neutral),
        ],
      ),
    );
  }
}

class _TripRouteStopsView extends StatelessWidget {
  const _TripRouteStopsView({
    required this.pickup,
    required this.destination,
    required this.platform,
  });

  final String pickup;
  final String destination;
  final String platform;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primaryGreen,
                shape: BoxShape.circle,
              ),
            ),
            Container(width: 2, height: 24, color: AppColors.border),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.forestGreen, width: 2),
              ),
            ),
          ],
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$pickup ($platform)',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Text(
                destination,
                style: AppTextStyles.bodyMedium.copyWith(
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
}
