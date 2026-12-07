import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';

/// Categories for student transit notifications.
enum NotificationCategory {
  all,
  serviceAlert,
  delay,
  arrival,
  announcement;

  String get label => switch (this) {
    NotificationCategory.all => 'All',
    NotificationCategory.serviceAlert => 'Alerts',
    NotificationCategory.delay => 'Delays',
    NotificationCategory.arrival => 'Arrivals',
    NotificationCategory.announcement => 'Announcements',
  };

  IconData get icon => switch (this) {
    NotificationCategory.all => Icons.notifications_none_rounded,
    NotificationCategory.serviceAlert => Icons.warning_amber_rounded,
    NotificationCategory.delay => Icons.timer_outlined,
    NotificationCategory.arrival => Icons.directions_bus_filled_rounded,
    NotificationCategory.announcement => Icons.campaign_outlined,
  };

  StatusType get badgeType => switch (this) {
    NotificationCategory.all => StatusType.neutral,
    NotificationCategory.serviceAlert => StatusType.warning,
    NotificationCategory.delay => StatusType.error,
    NotificationCategory.arrival => StatusType.success,
    NotificationCategory.announcement => StatusType.neutral,
  };

  Color get iconColor => switch (this) {
    NotificationCategory.all => AppColors.textSecondary,
    NotificationCategory.serviceAlert => AppColors.warning,
    NotificationCategory.delay => AppColors.error,
    NotificationCategory.arrival => AppColors.primaryGreen,
    NotificationCategory.announcement => AppColors.forestGreen,
  };
}

/// A notification entry for the student notification feed.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.category,
    this.isRead = false,
    this.routeId,
  });

  final String id;
  final String title;
  final String message;
  final String timestamp;
  final NotificationCategory category;
  final bool isRead;
  final String? routeId;

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? timestamp,
    NotificationCategory? category,
    bool? isRead,
    String? routeId,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
      routeId: routeId ?? this.routeId,
    );
  }
}
