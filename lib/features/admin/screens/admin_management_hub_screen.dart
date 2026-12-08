import 'package:campusride/features/admin/screens/admin_parent_support_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Screen hosting the primary administrative management hub linking to Users,
/// Buses, Routes, and Resource Assignments.
class AdminManagementHubScreen extends GetView<AdminController> {
  const AdminManagementHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Operations Management')),
      body: SafeArea(
        child: Obx(() {
          final usersCount = controller.users.length;
          final busesCount = controller.buses.length;
          final routesCount = controller.routes.length;

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              const AppSectionHeader(
                title: 'Core Asset Directories',
                padding: EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingSm,
                ),
              ),

              // 1. User Management
              _buildHubTile(
                icon: Icons.people_alt_outlined,
                title: 'User Management',
                subtitle:
                    'Students, fleet operators, and transit administrators',
                badgeLabel: '$usersCount Users',
                onTap: controller.goToUsers,
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              // 2. Bus Fleet Management
              _buildHubTile(
                icon: Icons.directions_bus_outlined,
                title: 'Bus Fleet Management',
                subtitle:
                    'Vehicle specs, seating capacities, and maintenance status',
                badgeLabel: '$busesCount Buses',
                onTap: controller.goToBuses,
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              // 3. Routes & Topologies
              _buildHubTile(
                icon: Icons.alt_route_rounded,
                title: 'Routes & Stop Topologies',
                subtitle:
                    'Corridor lines, operating hours, and sequential stop lists',
                badgeLabel: '$routesCount Routes',
                onTap: controller.goToRoutes,
              ),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),

              const AppSectionHeader(
                title: 'Operational Dispatching',
                padding: EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingSm,
                ),
              ),

              _buildHubTile(
                icon: Icons.support_agent,
                title: 'Guardian Support Inbox',
                subtitle:
                    'Review parent complaints, respond and publish announcements',
                badgeLabel: 'Support',
                onTap: () => Get.to(() => const AdminParentSupportPage()),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              // 4. Assignments
              _buildHubTile(
                icon: Icons.sync_alt_rounded,
                title: 'Resource Assignments',
                subtitle:
                    'Pair drivers to buses, buses to routes, and students to lines',
                badgeLabel: 'Active Matrix',
                badgeType: StatusType.success,
                onTap: controller.goToAssignments,
              ),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHubTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badgeLabel,
    StatusType badgeType = StatusType.neutral,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      child: Container(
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
              child: Icon(icon, color: AppColors.forestGreen, size: 24),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AppStatusBadge(label: badgeLabel, type: badgeType),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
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
