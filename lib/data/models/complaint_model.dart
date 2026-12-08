import 'package:flutter/material.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';

/// Status of an issue or feedback ticket.
enum ComplaintStatus {
  submitted,
  inReview,
  resolved;

  String get label => switch (this) {
    ComplaintStatus.submitted => 'Submitted',
    ComplaintStatus.inReview => 'Under Review',
    ComplaintStatus.resolved => 'Resolved',
  };

  StatusType get badgeType => switch (this) {
    ComplaintStatus.submitted => StatusType.neutral,
    ComplaintStatus.inReview => StatusType.warning,
    ComplaintStatus.resolved => StatusType.success,
  };

  IconData get icon => switch (this) {
    ComplaintStatus.submitted => Icons.send_outlined,
    ComplaintStatus.inReview => Icons.hourglass_top_rounded,
    ComplaintStatus.resolved => Icons.task_alt_rounded,
  };
}

/// A complaint or assistance ticket submitted by a student.
class ComplaintModel {
  const ComplaintModel({
    required this.id,
    required this.category,
    required this.subject,
    required this.description,
    required this.submittedAt,
    required this.status,
    this.busNumber,
    this.responseNote,
  });

  final String id;
  final String category;
  final String subject;
  final String description;
  final String submittedAt;
  final ComplaintStatus status;
  final String? busNumber;
  final String? responseNote;

  ComplaintModel copyWith({
    String? id,
    String? category,
    String? subject,
    String? description,
    String? submittedAt,
    ComplaintStatus? status,
    String? busNumber,
    String? responseNote,
  }) {
    return ComplaintModel(
      id: id ?? this.id,
      category: category ?? this.category,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      submittedAt: submittedAt ?? this.submittedAt,
      status: status ?? this.status,
      busNumber: busNumber ?? this.busNumber,
      responseNote: responseNote ?? this.responseNote,
    );
  }
}
