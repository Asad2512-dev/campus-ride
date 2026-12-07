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
          // Prototype state switcher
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
              // Notice banner indicating prototype simulation
              _buildDemoNoticeBanner(),

              // Stale signal alert if applicable
              if (state == TrackingState.staleLocation)
                _buildStaleWarningBanner(),

              // Map-like visual canvas area
              Expanded(
                child: Stack(
                  children: [
                    const _CampusMapCanvas(),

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
                              'Bus #04 • Blue Line (26 km/h)',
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
                      bottom: AppDimensions.spacingMd,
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
                      'University Library Plaza',
                      style: AppTextStyles.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Between North Quad & Student Union',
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

/// Custom painted static vector campus map illustration with route line and stops.
class _CampusMapCanvas extends StatelessWidget {
  const _CampusMapCanvas();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.mapCanvas,
      child: CustomPaint(painter: _CampusRoutePainter()),
    );
  }
}

class _CampusRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = AppColors.mapBackground;
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Draw campus landmark blocks
    final buildingPaint = Paint()..color = AppColors.mapBuilding;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.1, size.height * 0.12, 100, 70),
        const Radius.circular(8),
      ),
      buildingPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.65, size.height * 0.18, 90, 80),
        const Radius.circular(8),
      ),
      buildingPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.25, size.height * 0.65, 120, 75),
        const Radius.circular(8),
      ),
      buildingPaint,
    );

    // Draw campus roads
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 24
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final roadPath = Path()
      ..moveTo(size.width * 0.15, size.height * 0.85)
      ..lineTo(size.width * 0.25, size.height * 0.5)
      ..lineTo(size.width * 0.55, size.height * 0.45)
      ..lineTo(size.width * 0.82, size.height * 0.25);

    canvas.drawPath(roadPath, roadPaint);

    // Draw Transit Route Line
    final transitLinePaint = Paint()
      ..color = AppColors.primaryGreen
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(roadPath, transitLinePaint);

    // Stop 1 (Departed): North Quad
    _drawStop(
      canvas,
      Offset(size.width * 0.15, size.height * 0.85),
      'North Quad',
      isPassed: true,
      isTarget: false,
    );

    // Stop 2 (Departed): Engineering Hall
    _drawStop(
      canvas,
      Offset(size.width * 0.25, size.height * 0.5),
      'Engineering Hall',
      isPassed: true,
      isTarget: false,
    );

    // Stop 3 (Target): Library Plaza
    _drawStop(
      canvas,
      Offset(size.width * 0.55, size.height * 0.45),
      'Library Plaza',
      isPassed: false,
      isTarget: true,
    );

    // Stop 4 (Upcoming): Student Union
    _drawStop(
      canvas,
      Offset(size.width * 0.82, size.height * 0.25),
      'Student Union',
      isPassed: false,
      isTarget: false,
    );

    // Live Bus Marker positioned between Stop 2 and Stop 3
    final busPos = Offset(size.width * 0.42, size.height * 0.47);
    _drawBusMarker(canvas, busPos);
  }

  void _drawStop(
    Canvas canvas,
    Offset position,
    String label, {
    required bool isPassed,
    required bool isTarget,
  }) {
    if (isTarget) {
      // Pulsing outer halo for current target stop
      final haloPaint = Paint()
        ..color = AppColors.primaryGreen.withValues(alpha: 0.25);
      canvas.drawCircle(position, 16, haloPaint);
    }

    final stopCirclePaint = Paint()
      ..color = isPassed
          ? AppColors.primaryGreen
          : isTarget
          ? AppColors.primaryGreen
          : Colors.white;
    final stopBorderPaint = Paint()
      ..color = isPassed
          ? AppColors.primaryGreen
          : isTarget
          ? AppColors.forestGreen
          : AppColors.disabled
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawCircle(position, 7, stopCirclePaint);
    canvas.drawCircle(position, 7, stopBorderPaint);

    // Stop label text
    final textSpan = TextSpan(
      text: label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: isTarget ? FontWeight.w700 : FontWeight.w500,
        color: isTarget ? AppColors.forestGreen : AppColors.textPrimary,
        backgroundColor: Colors.white.withValues(alpha: 0.8),
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(position.dx - (textPainter.width / 2), position.dy + 12),
    );
  }

  void _drawBusMarker(Canvas canvas, Offset position) {
    // Shadow
    canvas.drawCircle(
      Offset(position.dx, position.dy + 3),
      14,
      Paint()..color = Colors.black.withValues(alpha: 0.16),
    );

    // Outer circle
    canvas.drawCircle(position, 14, Paint()..color = AppColors.forestGreen);

    // Inner icon representation
    final iconSpan = TextSpan(
      text: String.fromCharCode(Icons.directions_bus_rounded.codePoint),
      style: TextStyle(
        fontSize: 16,
        fontFamily: Icons.directions_bus_rounded.fontFamily,
        package: Icons.directions_bus_rounded.fontPackage,
        color: AppColors.textOnPrimary,
      ),
    );
    final iconPainter = TextPainter(
      text: iconSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    iconPainter.paint(
      canvas,
      Offset(
        position.dx - (iconPainter.width / 2),
        position.dy - (iconPainter.height / 2),
      ),
    );

    // Callout pill "Bus #04"
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(position.dx, position.dy - 20),
        width: 58,
        height: 18,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(pillRect, Paint()..color = AppColors.forestGreen);

    final pillSpan = const TextSpan(
      text: 'Bus #04',
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: AppColors.textOnPrimary,
      ),
    );
    final pillPainter = TextPainter(
      text: pillSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    pillPainter.paint(
      canvas,
      Offset(
        position.dx - (pillPainter.width / 2),
        position.dy - 20 - (pillPainter.height / 2),
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
