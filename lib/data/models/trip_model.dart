import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';

/// State of a campus commute trip.
enum TripState {
  active,
  upcoming,
  completed;

  String get label => switch (this) {
    TripState.active => 'In Transit',
    TripState.upcoming => 'Scheduled',
    TripState.completed => 'Completed',
  };

  StatusType get badgeType => switch (this) {
    TripState.active => StatusType.success,
    TripState.upcoming => StatusType.neutral,
    TripState.completed => StatusType.neutral,
  };

  IconData get icon => switch (this) {
    TripState.active => Icons.navigation_rounded,
    TripState.upcoming => Icons.event_available_rounded,
    TripState.completed => Icons.check_circle_outline_rounded,
  };

  Color get iconColor => switch (this) {
    TripState.active => AppColors.primaryGreen,
    TripState.upcoming => AppColors.warning,
    TripState.completed => AppColors.textSecondary,
  };
}

/// Represents a student's scheduled, current, or completed trip.
class TripModel {
  const TripModel({
    required this.id,
    required this.routeName,
    required this.busNumber,
    required this.pickupStop,
    required this.destinationStop,
    required this.scheduledDeparture,
    required this.estimatedOrActualTime,
    required this.state,
    required this.date,
    this.driverName = 'Marcus Vance',
    this.platformOrBay = 'Bay 2',
    this.etaMinutes = 4,
  });

  final String id;
  final String routeName;
  final String busNumber;
  final String pickupStop;
  final String destinationStop;
  final String scheduledDeparture;
  final String estimatedOrActualTime;
  final TripState state;
  final String date;
  final String driverName;
  final String platformOrBay;
  final int etaMinutes;

  bool get isActive => state == TripState.active;
  bool get isUpcoming => state == TripState.upcoming;
  bool get isCompleted => state == TripState.completed;
}
