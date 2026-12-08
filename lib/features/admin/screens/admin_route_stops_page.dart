import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Dedicated stop sequence editor for managing, adding, deleting,
/// and reordering stops along a specific route.
class AdminRouteStopsPage extends StatefulWidget {
  const AdminRouteStopsPage({super.key});

  @override
  State<AdminRouteStopsPage> createState() => _AdminRouteStopsPageState();
}

class _AdminRouteStopsPageState extends State<AdminRouteStopsPage> {
  final _addStopFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _timeController = TextEditingController(text: '08:50 AM');
  final _landmarkController = TextEditingController();

  bool _isAddingStop = false;

  @override
  void dispose() {
    _nameController.dispose();
    _timeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  Future<void> _handleAddStop(
    AdminController controller,
    String routeId,
  ) async {
    if (!_addStopFormKey.currentState!.validate()) return;

    await controller.addStopToRoute(
      routeId: routeId,
      name: _nameController.text.trim(),
      scheduledTime: _timeController.text.trim(),
      landmark: _landmarkController.text.trim(),
    );

    _nameController.clear();
    _landmarkController.clear();
    setState(() => _isAddingStop = false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Route Stops Sequence'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt_outlined),
            tooltip: 'Add Stop',
            onPressed: () => setState(() => _isAddingStop = !_isAddingStop),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final focused = controller.editingRoute.value;
          if (focused == null) {
            return const AppEmptyState(
              title: 'No Route Selected',
              message: 'Select a transit route to inspect its stop sequence.',
              icon: Icons.alt_route_rounded,
            );
          }

          final route = controller.routes.firstWhere(
            (r) => r.id == focused.id,
            orElse: () => focused,
          );

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // Route Summary Header Card
              _buildRouteHeader(route),

              const SizedBox(height: AppDimensions.spacingLg),

              // Add Stop Section if toggled
              if (_isAddingStop) ...[
                _buildAddStopCard(controller, route.id),
                const SizedBox(height: AppDimensions.spacingLg),
              ],

              // Section Title
              AppSectionHeader(
                title: 'Ordered Stops Timeline',
                actionLabel: '${route.stops.length} STOPS',
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingSm,
                ),
              ),

              // Stops Timeline
              if (route.stops.isEmpty)
                const AppEmptyState(
                  title: 'No Stops Configured',
                  message:
                      'This route has no designated pick-up or drop-off stops.',
                  icon: Icons.pin_drop_outlined,
                )
              else
                ...List.generate(route.stops.length, (index) {
                  final stop = route.stops[index];
                  final isFirst = index == 0;
                  final isLast = index == route.stops.length - 1;

                  return _buildStopItem(
                    controller: controller,
                    routeId: route.id,
                    stop: stop,
                    index: index,
                    isFirst: isFirst,
                    isLast: isLast,
                  );
                }),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildRouteHeader(dynamic route) {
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
              Text(
                route.identifier,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const AppStatusBadge(
                label: 'Active Route',
                type: StatusType.success,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            route.name,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${route.totalStops} Stops • Loop: ${route.estimatedLoopDurationMins}m • Active Bus: ${route.activeBusNumber}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddStopCard(AdminController controller, String routeId) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.primaryGreen, width: 1.5),
      ),
      child: Form(
        key: _addStopFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add New Sequence Stop',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestGreen,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => setState(() => _isAddingStop = false),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            AppTextField(
              label: 'Stop Name',
              hint: 'e.g., Gulgasht Colony, Multan',
              controller: _nameController,
              prefixIcon: Icons.place_outlined,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Stop name required' : null,
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Scheduled Arrival',
                    hint: '08:50 AM',
                    controller: _timeController,
                    prefixIcon: Icons.access_time_rounded,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: AppTextField(
                    label: 'Landmark Shelter',
                    hint: 'Near Gol Bagh, Multan',
                    controller: _landmarkController,
                    prefixIcon: Icons.apartment_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            AppButton(
              label: 'Insert Stop into Sequence',
              icon: Icons.add_rounded,
              size: AppButtonSize.medium,
              isLoading: controller.isActionLoading.value,
              onPressed: () => _handleAddStop(controller, routeId),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopItem({
    required AdminController controller,
    required String routeId,
    required StopModel stop,
    required int index,
    required bool isFirst,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vertical timeline node
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 14,
                  color: isFirst ? Colors.transparent : AppColors.primaryGreen,
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryGreen, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      '${stop.order}',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.forestGreen,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: AppDimensions.spacingMd),

          // Stop Content & Reorder Actions
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stop.name,
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Sched: ${stop.scheduledTime} • ${stop.landmark.isNotEmpty ? stop.landmark : "Regular Station"}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Move Up
                    if (!isFirst)
                      IconButton(
                        icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                        tooltip: 'Move Earlier in Sequence',
                        onPressed: () => controller.reorderRouteStops(
                          routeId,
                          index,
                          index - 1,
                        ),
                      ),

                    // Move Down
                    if (!isLast)
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_downward_rounded,
                          size: 18,
                        ),
                        tooltip: 'Move Later in Sequence',
                        onPressed: () => controller.reorderRouteStops(
                          routeId,
                          index,
                          index + 2,
                        ),
                      ),

                    // Delete Stop
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.error,
                      ),
                      tooltip: 'Remove Stop',
                      onPressed: () =>
                          controller.deleteStopFromRoute(routeId, stop.id),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
