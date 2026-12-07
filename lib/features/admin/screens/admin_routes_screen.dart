import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Screen 4: Route catalog showing route code, active vehicles, stop counts,
/// with routing to the dedicated stops editor and route topology forms.
class AdminRoutesScreen extends GetView<AdminController> {
  const AdminRoutesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Routes & Stop Topologies'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_road_rounded),
            tooltip: 'Create New Route',
            onPressed: () => controller.goToRouteForm(),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Loading campus routes...');
          }

          final routes = controller.filteredRoutes;
          final totalCount = controller.routes.length;

          return Column(
            children: [
              // Search Header
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
                child: AppTextField(
                  hint: 'Search routes by name or code...',
                  prefixIcon: Icons.search_rounded,
                  onChanged: (val) => controller.routeSearchQuery.value = val,
                ),
              ),

              const Divider(height: 1, color: AppColors.divider),

              // Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: AppDimensions.spacingSm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Showing ${routes.length} of $totalCount Transit Routes',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Route List or Empty State
              Expanded(
                child: routes.isEmpty
                    ? AppEmptyState(
                        title: 'No Routes Found',
                        message: 'No routes match your search criteria.',
                        icon: Icons.alt_route_rounded,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.pagePaddingH,
                          vertical: AppDimensions.spacingXs,
                        ),
                        itemCount: routes.length,
                        separatorBuilder: (_, index) =>
                            const Divider(height: 1, color: AppColors.divider),
                        itemBuilder: (context, index) {
                          final route = routes[index];
                          return _buildRouteRow(route);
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
        tooltip: 'Add Route',
        onPressed: () => controller.goToRouteForm(),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildRouteRow(RouteModel route) {
    return InkWell(
      onTap: () => controller.goToRouteStops(route),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingMd),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.softMint,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.alt_route_rounded,
                color: AppColors.forestGreen,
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
                          route.name,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      AppStatusBadge(
                        label: route.identifier,
                        type: StatusType.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${route.totalStops} Stops • ${route.estimatedLoopDurationMins} min loop • Bus ${route.activeBusNumber}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined, size: 20),
              color: AppColors.textSecondary,
              tooltip: 'Edit Route Metadata',
              onPressed: () => controller.goToRouteForm(route),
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
