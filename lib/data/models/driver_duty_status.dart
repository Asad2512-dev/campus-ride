import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';

/// Shift and duty status for campus shuttle drivers.
enum DriverDutyStatus {
  onDuty,
  onBreak,
  offDuty;

  String get label => switch (this) {
    DriverDutyStatus.onDuty => 'On Duty',
    DriverDutyStatus.onBreak => 'On Break',
    DriverDutyStatus.offDuty => 'Off Duty',
  };

  StatusType get badgeType => switch (this) {
    DriverDutyStatus.onDuty => StatusType.success,
    DriverDutyStatus.onBreak => StatusType.warning,
    DriverDutyStatus.offDuty => StatusType.neutral,
  };

  IconData get icon => switch (this) {
    DriverDutyStatus.onDuty => Icons.check_circle_rounded,
    DriverDutyStatus.onBreak => Icons.coffee_rounded,
    DriverDutyStatus.offDuty => Icons.bedtime_outlined,
  };

  Color get indicatorColor => switch (this) {
    DriverDutyStatus.onDuty => AppColors.primaryGreen,
    DriverDutyStatus.onBreak => AppColors.warning,
    DriverDutyStatus.offDuty => AppColors.textSecondary,
  };
}
