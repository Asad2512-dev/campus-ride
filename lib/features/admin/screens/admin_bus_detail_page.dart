import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Full-page detailed inspector for a transit bus asset with status toggles
/// and consequential decommissioning action.
class AdminBusDetailPage extends StatefulWidget {
  const AdminBusDetailPage({super.key});

  @override
  State<AdminBusDetailPage> createState() => _AdminBusDetailPageState();
}

class _AdminBusDetailPageState extends State<AdminBusDetailPage> {
  bool _showDecommissionConfirm = false;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Vehicle Telemetry & Specs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Vehicle',
            onPressed: () {
              final bus = controller.editingBus.value;
              if (bus != null) {
                controller.goToBusForm(bus);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final bus = controller.editingBus.value;

          if (bus == null) {
            return const Center(child: Text('No vehicle selected.'));
          }

          // Fetch fresh instance from controller list in case of updates
          final currentBus = controller.buses.firstWhere(
            (b) => b.id == bus.id,
            orElse: () => bus,
          );

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // Header Card
              _buildHeaderCard(currentBus),

              const SizedBox(height: AppDimensions.spacingLg),

              // Operational Status Quick Toggle
              _buildStatusToggleSection(controller, currentBus),

              const SizedBox(height: AppDimensions.spacingLg),

              // Technical Specifications Card
              _buildSpecsCard(currentBus),

              const SizedBox(height: AppDimensions.spacingLg),

              // Route & Driver Assignments Card
              _buildAssignmentsCard(currentBus),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),
              const SizedBox(height: AppDimensions.spacingMd),

              // Decommissioning Section
              _buildDecommissionSection(controller, currentBus),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeaderCard(BusModel bus) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.softMint,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              size: 28,
              color: AppColors.forestGreen,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      bus.busNumber,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppStatusBadge(
                      label: bus.status.label,
                      type: bus.status.badgeType,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${bus.plateNumber} • ${bus.modelYear}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusToggleSection(AdminController controller, BusModel bus) {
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
          Text('Change Operating Status', style: AppTextStyles.labelMedium),
          const SizedBox(height: AppDimensions.spacingSm),
          Row(
            children: [
              _buildStatusButton(
                label: 'On Route',
                targetStatus: BusStatus.onRoute,
                currentStatus: bus.status,
                onTap: () =>
                    controller.toggleBusStatus(bus.id, BusStatus.onRoute),
              ),
              const SizedBox(width: 6),
              _buildStatusButton(
                label: 'At Terminal',
                targetStatus: BusStatus.atTerminal,
                currentStatus: bus.status,
                onTap: () =>
                    controller.toggleBusStatus(bus.id, BusStatus.atTerminal),
              ),
              const SizedBox(width: 6),
              _buildStatusButton(
                label: 'Maintenance',
                targetStatus: BusStatus.maintenance,
                currentStatus: bus.status,
                onTap: () =>
                    controller.toggleBusStatus(bus.id, BusStatus.maintenance),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton({
    required String label,
    required BusStatus targetStatus,
    required BusStatus currentStatus,
    required VoidCallback onTap,
  }) {
    final isCurrent = targetStatus == currentStatus;

    return Expanded(
      child: InkWell(
        onTap: isCurrent ? null : onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isCurrent ? AppColors.forestGreen : AppColors.background,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            border: Border.all(
              color: isCurrent ? AppColors.forestGreen : AppColors.border,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelSmall.copyWith(
              color: isCurrent ? Colors.white : AppColors.textPrimary,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecsCard(BusModel bus) {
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
          Text('Specifications', style: AppTextStyles.labelMedium),
          const SizedBox(height: AppDimensions.spacingMd),
          _buildSpecRow('Seating Capacity', '${bus.capacityTotal} Passengers'),
          const Divider(height: 16, color: AppColors.divider),
          _buildSpecRow(
            'Current Speed',
            '${bus.speedKmH.toStringAsFixed(1)} km/h',
          ),
          const Divider(height: 16, color: AppColors.divider),
          _buildSpecRow('State of Charge / Fuel', '${bus.fuelLevelPercent}%'),
          const Divider(height: 16, color: AppColors.divider),
          _buildSpecRow(
            'Climate Control',
            bus.isAirConditioned ? 'Active A/C' : 'Standard Ventilation',
          ),
          const Divider(height: 16, color: AppColors.divider),
          _buildSpecRow(
            'Accessibility',
            bus.isWheelchairAccessible ? 'ADA Ramp Equipped' : 'Standard Step',
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentsCard(BusModel bus) {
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
          Text('Operational Linkages', style: AppTextStyles.labelMedium),
          const SizedBox(height: AppDimensions.spacingMd),
          _buildSpecRow('Assigned Route', bus.assignedRouteName),
          const Divider(height: 16, color: AppColors.divider),
          _buildSpecRow('Assigned Operator', bus.driverName),
          const Divider(height: 16, color: AppColors.divider),
          _buildSpecRow('Current Area', bus.currentLocationDescription),
          const Divider(height: 16, color: AppColors.divider),
          _buildSpecRow('Telemetry Update', bus.lastUpdatedTime),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.labelMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDecommissionSection(AdminController controller, BusModel bus) {
    if (_showDecommissionConfirm) {
      return Container(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Text(
                  'Confirm Decommissioning?',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'This will decommission ${bus.busNumber} (${bus.plateNumber}) and release its driver and route assignments.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    onPressed: () =>
                        setState(() => _showDecommissionConfirm = false),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: AppButton(
                    label: 'Decommission',
                    variant: AppButtonVariant.destructive,
                    size: AppButtonSize.small,
                    isLoading: controller.isActionLoading.value,
                    onPressed: () async {
                      final ok = await controller.deleteBus(bus.id);
                      if (ok && mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return AppButton(
      label: 'Decommission Vehicle from Fleet',
      icon: Icons.delete_outline_rounded,
      variant: AppButtonVariant.destructive,
      size: AppButtonSize.medium,
      onPressed: () => setState(() => _showDecommissionConfirm = true),
    );
  }
}
