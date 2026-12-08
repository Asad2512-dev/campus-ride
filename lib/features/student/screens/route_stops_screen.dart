import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Screen detailing the entire route schedule and ordered stop timeline.
class RouteStopsScreen extends GetView<StudentController> {
  const RouteStopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Route & Stops')),
      body: SafeArea(
        child: Obx(() {
          final route = controller.assignedRoute.value;

          if (route == null || route.stops.isEmpty) {
            return AppEmptyState(
              icon: Icons.alt_route_rounded,
              title: 'No Route Assigned',
              message:
                  'There is currently no shuttle route mapped to your active campus schedule.',
              actionLabel: 'Refresh Route Data',
              onAction: controller.loadStudentData,
            );
          }

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingLg,
            ),
            children: [
              // Route overview header card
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
                        Text(route.name, style: AppTextStyles.headingSmall),
                        AppStatusBadge(
                          label: route.identifier,
                          type: StatusType.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Text(
                      route.description,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    const Divider(color: AppColors.divider),
                    const SizedBox(height: AppDimensions.spacingMd),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _RouteMeta(
                          label: 'Total Stops',
                          value: '${route.totalStops} Stops',
                        ),
                        _RouteMeta(
                          label: 'Loop Duration',
                          value: '${route.estimatedLoopDurationMins} Mins',
                        ),
                        _RouteMeta(label: 'Frequency', value: 'Every 10 min'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Sequential Stops',
                      style: AppTextStyles.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Direction: Multan Loop',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingMd),

              // Vertical timeline of stops
              ...List.generate(route.stops.length, (index) {
                final stop = route.stops[index];
                final isFirst = index == 0;
                final isLast = index == route.stops.length - 1;

                return _StopTimelineItem(
                  stop: stop,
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
}

class _RouteMeta extends StatelessWidget {
  const _RouteMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _StopTimelineItem extends StatelessWidget {
  const _StopTimelineItem({
    required this.stop,
    required this.isFirst,
    required this.isLast,
  });

  final StopModel stop;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vertical timeline spine
          SizedBox(
            width: 32,
            child: Column(
              children: [
                // Top line segment
                Container(
                  width: 2,
                  height: 12,
                  color: isFirst
                      ? Colors.transparent
                      : stop.isCompleted
                      ? AppColors.primaryGreen
                      : AppColors.border,
                ),
                // Stop node icon
                _buildTimelineNode(),
                // Bottom line segment
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast
                        ? Colors.transparent
                        : stop.isCompleted
                        ? AppColors.primaryGreen
                        : AppColors.border,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: AppDimensions.spacingMd),

          // Stop Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingXl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          stop.name,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: stop.isCurrent
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: stop.isCompleted
                                ? AppColors.textSecondary
                                : AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      if (stop.isCurrent)
                        const AppStatusBadge(
                          label: 'Next Stop (3m)',
                          type: StatusType.success,
                          icon: Icons.directions_bus_rounded,
                        )
                      else if (stop.isCompleted)
                        Text(
                          stop.estimatedTime,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        )
                      else
                        Text(
                          stop.scheduledTime,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.pin_drop_outlined,
                        size: AppDimensions.iconSizeSm,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppDimensions.spacingXs),
                      Expanded(
                        child: Text(
                          stop.landmark,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineNode() {
    if (stop.isCompleted) {
      return Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(
          color: AppColors.primaryGreen,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 14,
          color: AppColors.textOnPrimary,
        ),
      );
    }

    if (stop.isCurrent) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: AppColors.softMint,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.forestGreen, width: 2),
        ),
        child: const Center(
          child: Icon(
            Icons.directions_bus_rounded,
            size: 13,
            color: AppColors.forestGreen,
          ),
        ),
      );
    }

    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.disabled, width: 2),
      ),
      child: Center(
        child: Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.disabled,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
