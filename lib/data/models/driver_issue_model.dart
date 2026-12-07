import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';

/// Severity level of a reported operational incident.
enum DriverIssueSeverity {
  low,
  medium,
  urgent;

  String get label => switch (this) {
    DriverIssueSeverity.low => 'Low Priority',
    DriverIssueSeverity.medium => 'Moderate',
    DriverIssueSeverity.urgent => 'Urgent / Safety',
  };

  StatusType get badgeType => switch (this) {
    DriverIssueSeverity.low => StatusType.neutral,
    DriverIssueSeverity.medium => StatusType.warning,
    DriverIssueSeverity.urgent => StatusType.error,
  };

  Color get color => switch (this) {
    DriverIssueSeverity.low => AppColors.textSecondary,
    DriverIssueSeverity.medium => AppColors.warning,
    DriverIssueSeverity.urgent => AppColors.error,
  };
}

/// Processing status of a driver incident ticket.
enum DriverIssueStatus {
  dispatched,
  investigating,
  resolved;

  String get label => switch (this) {
    DriverIssueStatus.dispatched => 'Dispatched',
    DriverIssueStatus.investigating => 'In Review',
    DriverIssueStatus.resolved => 'Resolved',
  };

  StatusType get badgeType => switch (this) {
    DriverIssueStatus.dispatched => StatusType.neutral,
    DriverIssueStatus.investigating => StatusType.warning,
    DriverIssueStatus.resolved => StatusType.success,
  };
}

/// Operational report submitted by a campus driver.
class DriverIssueReportModel {
  const DriverIssueReportModel({
    required this.id,
    required this.category,
    required this.severity,
    required this.title,
    required this.description,
    required this.vehicleNumber,
    required this.location,
    required this.reportedAt,
    required this.status,
    this.resolutionNote,
  });

  final String id;
  final String category;
  final DriverIssueSeverity severity;
  final String title;
  final String description;
  final String vehicleNumber;
  final String location;
  final String reportedAt;
  final DriverIssueStatus status;
  final String? resolutionNote;

  DriverIssueReportModel copyWith({
    String? id,
    String? category,
    DriverIssueSeverity? severity,
    String? title,
    String? description,
    String? vehicleNumber,
    String? location,
    String? reportedAt,
    DriverIssueStatus? status,
    String? resolutionNote,
  }) {
    return DriverIssueReportModel(
      id: id ?? this.id,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      description: description ?? this.description,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      location: location ?? this.location,
      reportedAt: reportedAt ?? this.reportedAt,
      status: status ?? this.status,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }
}
