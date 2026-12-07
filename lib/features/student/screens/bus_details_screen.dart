import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Screen displaying technical specifications, capacity, and status for the assigned shuttle.
class BusDetailsScreen extends GetView<StudentController> {
  const BusDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Bus Specifications')),
      body: SafeArea(
        child: Obx(() {
          final bus = controller.assignedBus.value;

          if (bus == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingLg,
            ),
            children: [
              // Vehicle Identity Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingLg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppColors.softMint,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusXl,
                        ),
                      ),
                      child: const Icon(
                        Icons.directions_bus_rounded,
                        color: AppColors.primaryGreen,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    Text(bus.busNumber, style: AppTextStyles.headingLarge),
                    const SizedBox(height: 2),
                    Text(
                      'License Plate: ${bus.plateNumber}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    AppStatusBadge(
                      label: bus.status.label,
                      type: bus.status.badgeType,
                      icon: Icons.circle,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              // Real-time Capacity Progress Box
              Container(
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
                        Expanded(
                          child: Text(
                            'Live Passenger Capacity',
                            style: AppTextStyles.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingSm),
                        Text(
                          '${bus.capacityOccupied} / ${bus.capacityTotal} Seats',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusFull,
                      ),
                      child: LinearProgressIndicator(
                        value: bus.occupancyRatio,
                        minHeight: 10,
                        backgroundColor: AppColors.disabledBackground,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Text(
                      '${bus.availableSeats} open seats remaining on the current trip.',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              const AppSectionHeader(
                title: 'Operational Information',
                padding: EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingSm,
                ),
              ),

              // Specs list rows
              _SpecRow(
                label: 'Assigned Route',
                value: bus.assignedRouteName,
                icon: Icons.alt_route_rounded,
              ),
              _SpecRow(
                label: 'Assigned Operator',
                value: bus.driverName,
                icon: Icons.person_outline_rounded,
              ),
              _SpecRow(
                label: 'Vehicle Model',
                value: bus.modelYear,
                icon: Icons.electric_bolt_rounded,
              ),
              _SpecRow(
                label: 'Current Telemetry Speed',
                value: '${bus.speedKmH.toStringAsFixed(1)} km/h',
                icon: Icons.speed_rounded,
              ),
              _SpecRow(
                label: 'Accessibility',
                value: bus.isWheelchairAccessible
                    ? 'Wheelchair Ramp Active'
                    : 'Standard Entrance',
                icon: Icons.accessible_rounded,
              ),
              _SpecRow(
                label: 'Climate Control',
                value: bus.isAirConditioned
                    ? 'Cabin Air Conditioned'
                    : 'Ventilated',
                icon: Icons.ac_unit_rounded,
                isLast: true,
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              AppButton(
                label: 'Track This Shuttle',
                icon: Icons.near_me_rounded,
                onPressed: () {
                  Get.back();
                  controller.goToTrackTab();
                },
              ),
              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isLast = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingMd),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : AppColors.divider,
            width: AppDimensions.dividerThickness,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: AppDimensions.iconSizeMd,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyles.labelMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
