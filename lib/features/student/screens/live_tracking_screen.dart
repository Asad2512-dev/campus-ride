import 'package:campusride/core/widgets/campus_map_canvas.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_error_state.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Screen providing simulated real-time campus shuttle tracking and stop countdowns.
class LiveTrackingScreen extends GetView<StudentController> {
  const LiveTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Live Shuttle Tracking'),
        actions: [
          // State switcher
          PopupMenuButton<TrackingState>(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Simulate Tracking States',
            onSelected: controller.setTrackingState,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: TrackingState.live,
                child: Text('State: Live Telemetry'),
              ),
              const PopupMenuItem(
                value: TrackingState.staleLocation,
                child: Text('State: Stale GPS (+8m)'),
              ),
              const PopupMenuItem(
                value: TrackingState.locationUnavailable,
                child: Text('State: Signal Lost'),
              ),
              const PopupMenuItem(
                value: TrackingState.loading,
                child: Text('State: Connecting Loader'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final state = controller.trackingState.value;

          if (state == TrackingState.loading) {
            return const AppLoader(
              message: 'Connecting to Campus Fleet Telemetry...',
            );
          }

          if (state == TrackingState.locationUnavailable) {
            return AppErrorState(
              icon: Icons.signal_cellular_connected_no_internet_0_bar_rounded,
              title: 'GPS Signal Lost',
              message:
                  'Shuttle #04 is currently out of beacon coverage (likely traversing the underground terminal). Location will resume once clear.',
              retryLabel: 'Re-sync Beacon',
              onRetry: () => controller.setTrackingState(TrackingState.live),
            );
          }

          return Column(
            children: [
              // Notice banner indicating simulation
              _buildDemoNoticeBanner(),

              // Stale signal alert if applicable
              if (state == TrackingState.staleLocation)
                _buildStaleWarningBanner(),

              // Map-like visual canvas area
              Expanded(
                child: Stack(
                  children: [
                    CampusMapCanvas(
                      key: ValueKey(controller.recenterTrigger.value),
                      stopNames:
                          controller.assignedRoute.value?.stops
                              .map((s) => s.name)
                              .toList() ??
                          const [],
                      progress: 2 / 6,
                    ),

                    // Floating telemetry badge
                    Positioned(
                      top: AppDimensions.spacingMd,
                      left: AppDimensions.pagePaddingH,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spacingMd,
                          vertical: AppDimensions.spacingSm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusFull,
                          ),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            Text(
                              'Bus #04 • Multan (26 km/h)',
                              style: AppTextStyles.labelSmall.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Floating Recenter Map Button
                    Positioned(
                      bottom: AppDimensions.spacing3xl,
                      right: AppDimensions.pagePaddingH,
                      child: FloatingActionButton.small(
                        heroTag: 'recenter_map',
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.forestGreen,
                        elevation: 2,
                        onPressed: controller.recenterMap,
                        tooltip: 'Recenter on Bus #04',
                        child: const Icon(Icons.my_location_rounded),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom information panel
              _buildBottomInfoPanel(context),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildDemoNoticeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pagePaddingH,
        vertical: 6,
      ),
      color: AppColors.softMint,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.sensors_outlined,
            size: AppDimensions.iconSizeSm,
            color: AppColors.primaryGreen,
          ),
          const SizedBox(width: AppDimensions.spacingXs),
          Text(
            'Demo Simulation • No Live GPS Required',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.forestGreen,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaleWarningBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pagePaddingH,
        vertical: 8,
      ),
      color: AppColors.warningLight,
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: AppDimensions.iconSizeSm,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Text(
              'Location stale: Last pinged 8 minutes ago. Reconnecting...',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => controller.setTrackingState(TrackingState.live),
            child: Text(
              'Force Refresh',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInfoPanel(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.pagePaddingH,
        AppDimensions.spacingLg,
        AppDimensions.pagePaddingH,
        AppDimensions.spacingXl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(
            color: AppColors.divider,
            width: AppDimensions.dividerThickness,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Next stop countdown row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT STOP (DEMO ETA)',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Gulgasht Colony',
                      style: AppTextStyles.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Gulgasht Colony, Multan',
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingMd,
                  vertical: AppDimensions.spacingSm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Column(
                  children: [
                    Text(
                      '3 MIN',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '08:33 AM',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primaryGreen,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.spacingMd),
          const Divider(color: AppColors.divider),
          const SizedBox(height: AppDimensions.spacingMd),

          // Metadata badges
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _TeleMetric(
                label: 'Telemetry Ping',
                value: controller.lastUpdatedText.value,
              ),
              _TeleMetric(label: 'Onboard Capacity', value: '18/36 (Moderate)'),
              _TeleMetric(label: 'Driver', value: 'Marcus Vance'),
            ],
          ),

          const SizedBox(height: AppDimensions.spacingLg),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'View Route & 7 Stops',
                  variant: AppButtonVariant.outlined,
                  size: AppButtonSize.small,
                  icon: Icons.alt_route_rounded,
                  onPressed: controller.goToRouteStops,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: AppButton(
                  label: 'Bus Specifications',
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  icon: Icons.info_outline_rounded,
                  onPressed: controller.goToBusDetails,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeleMetric extends StatelessWidget {
  const _TeleMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            value,
            style: AppTextStyles.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
