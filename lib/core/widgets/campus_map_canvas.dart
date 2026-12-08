import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';

/// Custom painted static vector campus map illustration with route line and stops.
class CampusMapCanvas extends StatelessWidget {
  const CampusMapCanvas({
    super.key,
    this.progress = 0.42,
    this.stopNames = const [
      'North Quad',
      'Engineering Hall',
      'Library Plaza',
      'Student Union',
    ],
  });
  final double progress;
  final List<String> stopNames;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.mapCanvas,
      child: CustomPaint(painter: _CampusRoutePainter(progress, stopNames)),
    );
  }
}

class _CampusRoutePainter extends CustomPainter {
  _CampusRoutePainter(this.progress, this.stopNames);
  final List<String> stopNames;
  final double progress;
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

    final metric = roadPath.computeMetrics().first;
    for (var i = 0; i < stopNames.length; i++) {
      final ratio = stopNames.length < 2 ? 0.0 : i / (stopNames.length - 1);
      final position = metric
          .getTangentForOffset(metric.length * ratio)!
          .position;
      _drawStop(
        canvas,
        position,
        stopNames.length <= 4 ? stopNames[i] : '${i + 1}',
        isPassed: ratio < progress,
        isTarget: (ratio - progress).abs() < 0.1,
      );
    }
    final busPos = metric
        .getTangentForOffset(metric.length * progress.clamp(0, 1))!
        .position;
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) =>
      oldDelegate is _CampusRoutePainter &&
      (oldDelegate.progress != progress || oldDelegate.stopNames != stopNames);
}
