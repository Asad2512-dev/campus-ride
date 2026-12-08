import 'package:campusride/data/demo/multan_locations.dart';
import 'package:campusride/core/widgets/campus_map_canvas.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/features/admin/admin_controller.dart';

enum _FleetViewFilter { all, enRoute, issues }

/// Screen 6: Live fleet tracking visualization, vehicle telemetry monitors,
/// and incident ticket management.
class AdminLiveFleetScreen extends StatefulWidget {
  const AdminLiveFleetScreen({super.key});

  @override
  State<AdminLiveFleetScreen> createState() => _AdminLiveFleetScreenState();
}

class _AdminLiveFleetScreenState extends State<AdminLiveFleetScreen> {
  _FleetViewFilter _filter = _FleetViewFilter.all;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Live Fleet & Incidents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Telemetry',
            onPressed: controller.loadAdminData,
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Connecting to fleet telemetry...');
          }

          final buses = controller.buses;
          final issues = controller.issues;

          final displayedBuses = buses.where((b) {
            if (_filter == _FleetViewFilter.enRoute) {
              return b.status == BusStatus.onRoute;
            }
            return true;
          }).toList();

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // Simulation Notice
              _buildSimulationNotice(),

              const SizedBox(height: AppDimensions.spacingMd),

              // Filter Chips
              _buildFilterChips(buses.length, issues.length),

              const SizedBox(height: AppDimensions.spacingLg),

              // Map-like Mock Fleet Visualization
              if (_filter != _FleetViewFilter.issues) ...[
                _buildFleetMapCanvas(displayedBuses),
                const SizedBox(height: AppDimensions.spacingLg),
              ],

              // Section: Fleet Telemetry List
              if (_filter != _FleetViewFilter.issues) ...[
                AppSectionHeader(
                  title: 'Fleet Vehicles (${displayedBuses.length})',
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingSm,
                  ),
                ),
                ...displayedBuses.map(_buildBusTelemetryCard),
                const SizedBox(height: AppDimensions.spacingLg),
              ],

              // Section: Operational Service Incidents
              if (_filter != _FleetViewFilter.enRoute) ...[
                AppSectionHeader(
                  title: 'Incident Dispatches (${issues.length})',
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingSm,
                  ),
                ),
                ...issues.map((iss) => _buildIssueCard(controller, iss)),
              ],

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSimulationNotice() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingSm),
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
              'Sample Telemetry • Positions, speeds, and GPS pings are simulated for demonstration.',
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

  Widget _buildFilterChips(int totalBuses, int totalIssues) {
    return Row(
      children: [
        _buildFilterChip(
          label: 'All Vehicles ($totalBuses)',
          isSelected: _filter == _FleetViewFilter.all,
          onTap: () => setState(() => _filter = _FleetViewFilter.all),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        _buildFilterChip(
          label: 'En Route',
          isSelected: _filter == _FleetViewFilter.enRoute,
          onTap: () => setState(() => _filter = _FleetViewFilter.enRoute),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        _buildFilterChip(
          label: 'Issues ($totalIssues)',
          isSelected: _filter == _FleetViewFilter.issues,
          onTap: () => setState(() => _filter = _FleetViewFilter.issues),
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.forestGreen : AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            border: Border.all(
              color: isSelected ? AppColors.forestGreen : AppColors.border,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelSmall.copyWith(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFleetMapCanvas(List<BusModel> buses) {
    final activeBuses = buses
        .where((b) => b.status == BusStatus.onRoute)
        .length;
    return Container(
      height: 220,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.mapPlaceholder,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CampusMapCanvas(
              stopNames: MultanLocations.stops.keys.toList(),
              showRoute: false,
              fleetPositions: {
                for (final bus in buses)
                  if (MultanLocations.stops.keys.any(
                    (name) => bus.currentLocationDescription.startsWith(name),
                  ))
                    bus.busNumber:
                        MultanLocations.stops[MultanLocations.stops.keys
                            .firstWhere(
                              (name) => bus.currentLocationDescription
                                  .startsWith(name),
                            )]!,
              },
            ),
          ),

          // Overlay pill: Active buses
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$activeBuses Active Shuttles Broadcasting Telemetry',
                    style: AppTextStyles.labelSmall.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Overlay pill: Coverage
          Positioned(
            bottom: 40,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Multan • 3 Lines Active',
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusTelemetryCard(BusModel bus) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${bus.busNumber} (${bus.plateNumber})',
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              AppStatusBadge(
                label: bus.status.label,
                type: bus.status.badgeType,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Route: ${bus.assignedRouteName} • Operator: ${bus.driverName}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${bus.currentLocationDescription} • ${bus.lastUpdatedTime}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${bus.speedKmH.toStringAsFixed(0)} km/h',
                style: AppTextStyles.labelSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.forestGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIssueCard(
    AdminController controller,
    DriverIssueReportModel report,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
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
                  '${report.id} • ${report.reportedAt}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppStatusBadge(
                label: report.severity.label,
                type: report.severity.badgeType,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            report.title,
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            report.description,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${report.location} • ${report.vehicleNumber}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<DriverIssueStatus>(
                tooltip: 'Update Status',
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    border: Border.all(color: AppColors.primaryGreen),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        report.status.label,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        size: 14,
                        color: AppColors.forestGreen,
                      ),
                    ],
                  ),
                ),
                onSelected: (newStatus) =>
                    controller.updateIssueStatus(report.id, newStatus),
                itemBuilder: (context) {
                  return DriverIssueStatus.values.map((s) {
                    return PopupMenuItem(value: s, child: Text(s.label));
                  }).toList();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
