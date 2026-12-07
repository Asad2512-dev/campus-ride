import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Screen 3: Transit fleet inventory directory with search, status filtering,
/// quick status toggling, and links to details and creation form.
class AdminBusesScreen extends GetView<AdminController> {
  const AdminBusesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bus Fleet Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Add New Bus',
            onPressed: () => controller.goToBusForm(),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Loading fleet assets...');
          }

          final buses = controller.filteredBuses;
          final totalCount = controller.buses.length;

          return Column(
            children: [
              // Search & Status Filter
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
                child: Column(
                  children: [
                    AppTextField(
                      hint: 'Search by bus #, plate, or route...',
                      prefixIcon: Icons.search_rounded,
                      onChanged: (val) => controller.busSearchQuery.value = val,
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    _buildStatusFilterChips(),
                  ],
                ),
              ),

              const Divider(height: 1, color: AppColors.divider),

              // Bus Count Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: AppDimensions.spacingSm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Showing ${buses.length} of $totalCount Registered Buses',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Bus List or Empty State
              Expanded(
                child: buses.isEmpty
                    ? AppEmptyState(
                        title: 'No Buses Found',
                        message:
                            'No vehicles match your active search or status criteria.',
                        icon: Icons.directions_bus_filled_outlined,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.pagePaddingH,
                          vertical: AppDimensions.spacingXs,
                        ),
                        itemCount: buses.length,
                        separatorBuilder: (_, index) =>
                            const Divider(height: 1, color: AppColors.divider),
                        itemBuilder: (context, index) {
                          final bus = buses[index];
                          return _buildBusRow(bus);
                        },
                      ),
              ),
            ],
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        tooltip: 'Enroll New Bus',
        onPressed: () => controller.goToBusForm(),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildStatusFilterChips() {
    return Obx(() {
      final selected = controller.busStatusFilter.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(
              label: 'All Statuses',
              isSelected: selected == null,
              onTap: () => controller.busStatusFilter.value = null,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            _buildFilterChip(
              label: 'On Route',
              isSelected: selected == BusStatus.onRoute,
              onTap: () => controller.busStatusFilter.value = BusStatus.onRoute,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            _buildFilterChip(
              label: 'At Terminal',
              isSelected: selected == BusStatus.atTerminal,
              onTap: () =>
                  controller.busStatusFilter.value = BusStatus.atTerminal,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            _buildFilterChip(
              label: 'Maintenance',
              isSelected: selected == BusStatus.maintenance,
              onTap: () =>
                  controller.busStatusFilter.value = BusStatus.maintenance,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.forestGreen : AppColors.background,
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

  Widget _buildBusRow(BusModel bus) {
    return InkWell(
      onTap: () => controller.goToBusDetail(bus),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingMd),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bus.status == BusStatus.onRoute
                    ? AppColors.softMint
                    : bus.status == BusStatus.maintenance
                    ? AppColors.errorLight
                    : AppColors.background,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                Icons.directions_bus_rounded,
                color: bus.status == BusStatus.onRoute
                    ? AppColors.forestGreen
                    : bus.status == BusStatus.maintenance
                    ? AppColors.error
                    : AppColors.textSecondary,
                size: 20,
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
                          bus.busNumber,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      AppStatusBadge(
                        label: bus.status.label,
                        type: bus.status.badgeType,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${bus.plateNumber} • ${bus.assignedRouteName} • ${bus.capacityTotal} seats',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
