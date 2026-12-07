import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/features/admin/admin_controller.dart';

enum _AssignmentMode { driverToBus, busToRoute, studentToRoute }

/// Screen 5: Practical dispatcher resource assignment console linking
/// drivers to buses, buses to routes, and students to transit corridors.
class AdminAssignmentsScreen extends StatefulWidget {
  const AdminAssignmentsScreen({super.key});

  @override
  State<AdminAssignmentsScreen> createState() => _AdminAssignmentsScreenState();
}

class _AdminAssignmentsScreenState extends State<AdminAssignmentsScreen> {
  _AssignmentMode _mode = _AssignmentMode.driverToBus;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Resource Assignments')),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Loading assignment matrix...');
          }

          return Column(
            children: [
              // Assignment Mode Segmented Control
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: AppDimensions.spacingSm,
                ),
                child: Row(
                  children: [
                    _buildModeButton(
                      label: 'Driver ➔ Bus',
                      targetMode: _AssignmentMode.driverToBus,
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    _buildModeButton(
                      label: 'Bus ➔ Route',
                      targetMode: _AssignmentMode.busToRoute,
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    _buildModeButton(
                      label: 'Student ➔ Route',
                      targetMode: _AssignmentMode.studentToRoute,
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: AppColors.divider),

              // Active Assignment Section
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
                  children: [
                    if (_mode == _AssignmentMode.driverToBus)
                      _buildDriverToBusSection(controller)
                    else if (_mode == _AssignmentMode.busToRoute)
                      _buildBusToRouteSection(controller)
                    else
                      _buildStudentToRouteSection(controller),
                    const SizedBox(height: AppDimensions.spacing3xl),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildModeButton({
    required String label,
    required _AssignmentMode targetMode,
  }) {
    final isSelected = _mode == targetMode;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _mode = targetMode),
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.forestGreen : AppColors.background,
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

  // 1. Driver ➔ Bus
  Widget _buildDriverToBusSection(AdminController controller) {
    final buses = controller.buses;
    final drivers = controller.users
        .where((u) => u.role == UserRole.driver)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoBox(
          'Pair certified transit operators to fleet vehicles. Changes take effect on active driver dashboards.',
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        ...buses.map((bus) {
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
                  'Route: ${bus.assignedRouteName}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Row(
                  children: [
                    const Icon(
                      Icons.badge_outlined,
                      size: 16,
                      color: AppColors.forestGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Current: ${bus.driverName}',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      tooltip: 'Reassign Operator',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softMint,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusSm,
                          ),
                          border: Border.all(color: AppColors.primaryGreen),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Reassign',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.forestGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_drop_down,
                              size: 16,
                              color: AppColors.forestGreen,
                            ),
                          ],
                        ),
                      ),
                      onSelected: (driverName) => controller.assignDriverToBus(
                        driverName: driverName,
                        busId: bus.id,
                      ),
                      itemBuilder: (context) {
                        return [
                          const PopupMenuItem(
                            value: 'Unassigned',
                            child: Text('Unassigned (No Operator)'),
                          ),
                          ...drivers.map((d) {
                            return PopupMenuItem(
                              value: d.name,
                              child: Text('${d.name} (${d.identifier})'),
                            );
                          }),
                        ];
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // 2. Bus ➔ Route
  Widget _buildBusToRouteSection(AdminController controller) {
    final routes = controller.routes;
    final buses = controller.buses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoBox(
          'Assign available buses to active routes. Inactive or maintenance vehicles are blocked from assignment.',
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        ...routes.map((route) {
          final assignedBus = buses.firstWhereOrNull(
            (b) => b.assignedRouteId == route.id,
          );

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
                      route.name,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppStatusBadge(
                      label: route.identifier,
                      type: StatusType.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${route.totalStops} Stops • Schedule: ${route.operatingHours}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Row(
                  children: [
                    const Icon(
                      Icons.directions_bus_rounded,
                      size: 16,
                      color: AppColors.forestGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      assignedBus != null
                          ? 'Bus: ${assignedBus.busNumber} (${assignedBus.plateNumber})'
                          : 'No active bus assigned',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: assignedBus != null
                            ? AppColors.textPrimary
                            : AppColors.error,
                      ),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      tooltip: 'Select Bus for Route',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softMint,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusSm,
                          ),
                          border: Border.all(color: AppColors.primaryGreen),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Assign Bus',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.forestGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_drop_down,
                              size: 16,
                              color: AppColors.forestGreen,
                            ),
                          ],
                        ),
                      ),
                      onSelected: (busId) => controller.assignBusToRoute(
                        busId: busId,
                        routeId: route.id,
                      ),
                      itemBuilder: (context) {
                        return buses.map((b) {
                          final isMaintenance =
                              b.status == BusStatus.maintenance;
                          return PopupMenuItem(
                            value: b.id,
                            enabled: !isMaintenance,
                            child: Row(
                              children: [
                                Text('${b.busNumber} (${b.plateNumber})'),
                                const Spacer(),
                                if (isMaintenance)
                                  const Text(
                                    ' [Maintenance - Blocked]',
                                    style: TextStyle(
                                      color: AppColors.error,
                                      fontSize: 10,
                                    ),
                                  )
                                else
                                  Text(
                                    ' [${b.status.label}]',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // 3. Student ➔ Route
  Widget _buildStudentToRouteSection(AdminController controller) {
    final students = controller.users
        .where((u) => u.role == UserRole.student)
        .toList();
    final routes = controller.routes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoBox(
          'Connect registered students with primary shuttle lines for targeted ETA notifications and pass validity.',
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        ...students.map((student) {
          return Container(
            margin: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.softMint,
                  child: Text(
                    student.initials,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.forestGreen,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${student.identifier} • ${student.department}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Link Primary Line',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softMint,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSm,
                      ),
                      border: Border.all(color: AppColors.primaryGreen),
                    ),
                    child: Text(
                      'Link Line',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onSelected: (routeId) => controller.assignStudentToRoute(
                    studentIdentifier: student.identifier,
                    routeId: routeId,
                  ),
                  itemBuilder: (context) {
                    return routes.map((r) {
                      return PopupMenuItem(
                        value: r.id,
                        child: Text('${r.name} (${r.identifier})'),
                      );
                    }).toList();
                  },
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildInfoBox(String text) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.forestGreen,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
