import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/features/driver/driver_controller.dart';

enum _HistoryFilter { all, today, pastWeek }

/// Driver Trip History Screen.
///
/// Shows a chronological log of past shuttle runs, duration metrics, passenger counts,
/// vehicle numbers, and punctuality flags with simple filtering.
class DriverTripHistoryScreen extends StatefulWidget {
  const DriverTripHistoryScreen({super.key});

  @override
  State<DriverTripHistoryScreen> createState() =>
      _DriverTripHistoryScreenState();
}

class _DriverTripHistoryScreenState extends State<DriverTripHistoryScreen> {
  _HistoryFilter _selectedFilter = _HistoryFilter.all;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DriverController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Trip History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Logs',
            onPressed: controller.loadDriverData,
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Loading trip logs...');
          }

          final trips = controller.tripHistory;

          // Apply local filter
          final filteredTrips = trips.where((t) {
            switch (_selectedFilter) {
              case _HistoryFilter.all:
                return true;
              case _HistoryFilter.today:
                return t.date.toLowerCase().contains('today') ||
                    t.date.contains('2026-10-24');
              case _HistoryFilter.pastWeek:
                return true;
            }
          }).toList();

          return Column(
            children: [
              // Filter Chips Row
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: AppDimensions.spacingSm,
                ),
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: 'All Runs (${trips.length})',
                      filter: _HistoryFilter.all,
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    _buildFilterChip(
                      label: 'Today',
                      filter: _HistoryFilter.today,
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    _buildFilterChip(
                      label: 'Past 7 Days',
                      filter: _HistoryFilter.pastWeek,
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: AppColors.divider),

              // Content List or Empty State
              Expanded(
                child: filteredTrips.isEmpty
                    ? AppEmptyState(
                        title: 'No Recorded Trips',
                        message: _selectedFilter == _HistoryFilter.today
                            ? 'No shuttle runs recorded for today yet. Completed trips will appear here.'
                            : 'There are no historical trips matching this filter.',
                        icon: Icons.history_toggle_off_rounded,
                      )
                    : RefreshIndicator(
                        onRefresh: controller.loadDriverData,
                        color: AppColors.primaryGreen,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.pagePaddingH,
                            vertical: AppDimensions.spacingMd,
                          ),
                          children: [
                            // Summary Stats Banner
                            _buildHistoryStatsBanner(trips),

                            const SizedBox(height: AppDimensions.spacingLg),

                            const AppSectionHeader(
                              title: 'Chronological Logs',
                              padding: EdgeInsets.symmetric(
                                vertical: AppDimensions.spacingSm,
                              ),
                            ),

                            ...filteredTrips.map(_buildTripHistoryCard),

                            const SizedBox(height: AppDimensions.spacing3xl),
                          ],
                        ),
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required _HistoryFilter filter,
  }) {
    final isSelected = _selectedFilter == filter;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryGreen
              : AppColors.border.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          border: Border.all(
            color: isSelected ? AppColors.forestGreen : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryStatsBanner(List<DriverTripModel> trips) {
    final totalCompleted = trips
        .where((t) => t.status == DriverTripState.completed)
        .length;
    final totalPassengers = trips.fold<int>(
      0,
      (sum, t) => sum + t.passengersBoarded,
    );
    final avgDuration = trips.isNotEmpty
        ? (trips.fold<int>(0, (sum, t) => sum + t.durationMinutes) /
                  trips.length)
              .round()
        : 0;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: AppColors.primaryGreen.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCol('Completed', '$totalCompleted Runs'),
          Container(height: 28, width: 1, color: AppColors.divider),
          _buildStatCol('Passengers', '$totalPassengers Pax'),
          Container(height: 28, width: 1, color: AppColors.divider),
          _buildStatCol('Avg Loop', '$avgDuration Mins'),
        ],
      ),
    );
  }

  Widget _buildStatCol(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.forestGreen,
          ),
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

  Widget _buildTripHistoryCard(DriverTripModel trip) {
    final tripLabel = trip.tripNumber.startsWith('Trip')
        ? trip.tripNumber
        : 'Trip #${trip.tripNumber}';
    final vehicleLabel = trip.busNumber.startsWith('Bus')
        ? trip.busNumber
        : 'Bus #${trip.busNumber}';

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Trip ID, Date & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '$tripLabel • ${trip.date}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppStatusBadge(
                label: trip.status.label,
                type: trip.status.badgeType,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXs),

          // Route Name
          Text(
            trip.routeName,
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),

          // Vehicle info
          Row(
            children: [
              const Icon(
                Icons.directions_bus_rounded,
                size: 14,
                color: AppColors.forestGreen,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '$vehicleLabel (${trip.plateNumber})',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              if (trip.isDelayed)
                const AppStatusBadge(
                  label: 'Delayed (+6m)',
                  type: StatusType.warning,
                )
              else
                const AppStatusBadge(
                  label: 'On Schedule',
                  type: StatusType.success,
                ),
            ],
          ),

          const SizedBox(height: AppDimensions.spacingSm),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: AppDimensions.spacingSm),

          // Timing & Boarding details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailInfo(
                icon: Icons.schedule_rounded,
                label: 'Departed',
                value: trip.startTimeActual ?? trip.startTimeScheduled,
              ),
              _buildDetailInfo(
                icon: Icons.timer_outlined,
                label: 'Duration',
                value: '${trip.durationMinutes} mins',
              ),
              _buildDetailInfo(
                icon: Icons.people_outline_rounded,
                label: 'Boarded',
                value: '${trip.passengersBoarded} pax',
              ),
              _buildDetailInfo(
                icon: Icons.pin_drop_outlined,
                label: 'Stops',
                value: '${trip.totalStops} stops',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: AppColors.textSecondary),
            const SizedBox(width: 3),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
