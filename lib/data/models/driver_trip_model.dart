import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';

/// State of an operator's assigned shuttle run.
enum DriverTripState {
  notStarted,
  active,
  completed;

  String get label => switch (this) {
    DriverTripState.notStarted => 'Not Started',
    DriverTripState.active => 'In Progress',
    DriverTripState.completed => 'Completed',
  };

  StatusType get badgeType => switch (this) {
    DriverTripState.notStarted => StatusType.neutral,
    DriverTripState.active => StatusType.success,
    DriverTripState.completed => StatusType.neutral,
  };

  IconData get icon => switch (this) {
    DriverTripState.notStarted => Icons.schedule_rounded,
    DriverTripState.active => Icons.navigation_rounded,
    DriverTripState.completed => Icons.check_circle_outline_rounded,
  };

  Color get color => switch (this) {
    DriverTripState.notStarted => AppColors.textSecondary,
    DriverTripState.active => AppColors.primaryGreen,
    DriverTripState.completed => AppColors.forestGreen,
  };
}

/// Represents an assigned or executed trip for a driver.
class DriverTripModel {
  const DriverTripModel({
    required this.id,
    required this.tripNumber,
    required this.routeId,
    required this.routeName,
    required this.busNumber,
    required this.plateNumber,
    required this.startTimeScheduled,
    required this.endTimeScheduled,
    required this.status,
    required this.date,
    this.startTimeActual,
    this.endTimeActual,
    this.currentStopIndex = 0,
    this.totalStops = 7,
    this.passengersBoarded = 18,
    this.durationMinutes = 0,
    this.isDelayed = false,
  });

  final String id;
  final String tripNumber;
  final String routeId;
  final String routeName;
  final String busNumber;
  final String plateNumber;
  final String startTimeScheduled;
  final String endTimeScheduled;
  final DriverTripState status;
  final String date;
  final String? startTimeActual;
  final String? endTimeActual;
  final int currentStopIndex;
  final int totalStops;
  final int passengersBoarded;
  final int durationMinutes;
  final bool isDelayed;

  bool get isNotStarted => status == DriverTripState.notStarted;
  bool get isActive => status == DriverTripState.active;
  bool get isCompleted => status == DriverTripState.completed;

  double get progressRatio =>
      totalStops > 0 ? (currentStopIndex / totalStops).clamp(0.0, 1.0) : 0.0;

  DriverTripModel copyWith({
    String? id,
    String? tripNumber,
    String? routeId,
    String? routeName,
    String? busNumber,
    String? plateNumber,
    String? startTimeScheduled,
    String? endTimeScheduled,
    DriverTripState? status,
    String? date,
    String? startTimeActual,
    String? endTimeActual,
    int? currentStopIndex,
    int? totalStops,
    int? passengersBoarded,
    int? durationMinutes,
    bool? isDelayed,
  }) {
    return DriverTripModel(
      id: id ?? this.id,
      tripNumber: tripNumber ?? this.tripNumber,
      routeId: routeId ?? this.routeId,
      routeName: routeName ?? this.routeName,
      busNumber: busNumber ?? this.busNumber,
      plateNumber: plateNumber ?? this.plateNumber,
      startTimeScheduled: startTimeScheduled ?? this.startTimeScheduled,
      endTimeScheduled: endTimeScheduled ?? this.endTimeScheduled,
      status: status ?? this.status,
      date: date ?? this.date,
      startTimeActual: startTimeActual ?? this.startTimeActual,
      endTimeActual: endTimeActual ?? this.endTimeActual,
      currentStopIndex: currentStopIndex ?? this.currentStopIndex,
      totalStops: totalStops ?? this.totalStops,
      passengersBoarded: passengersBoarded ?? this.passengersBoarded,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isDelayed: isDelayed ?? this.isDelayed,
    );
  }
}
