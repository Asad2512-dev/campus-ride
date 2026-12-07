import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';

/// Account standing and verification statuses.
enum AccountStatus {
  active,
  pendingApproval,
  disabled,
  unauthorized;

  String get displayName => switch (this) {
    AccountStatus.active => 'Active Account',
    AccountStatus.pendingApproval => 'Pending Approval',
    AccountStatus.disabled => 'Account Disabled',
    AccountStatus.unauthorized => 'Unauthorized Access',
  };

  String get badgeLabel => switch (this) {
    AccountStatus.active => 'Active',
    AccountStatus.pendingApproval => 'Under Review',
    AccountStatus.disabled => 'Deactivated',
    AccountStatus.unauthorized => 'Access Denied',
  };

  StatusType get badgeType => switch (this) {
    AccountStatus.active => StatusType.success,
    AccountStatus.pendingApproval => StatusType.warning,
    AccountStatus.disabled => StatusType.error,
    AccountStatus.unauthorized => StatusType.error,
  };

  IconData get icon => switch (this) {
    AccountStatus.active => Icons.verified_user_outlined,
    AccountStatus.pendingApproval => Icons.hourglass_top_rounded,
    AccountStatus.disabled => Icons.block_rounded,
    AccountStatus.unauthorized => Icons.gpp_bad_rounded,
  };

  Color get iconColor => switch (this) {
    AccountStatus.active => AppColors.primaryGreen,
    AccountStatus.pendingApproval => AppColors.warning,
    AccountStatus.disabled => AppColors.error,
    AccountStatus.unauthorized => AppColors.error,
  };

  String get title => switch (this) {
    AccountStatus.active => 'Account Verified',
    AccountStatus.pendingApproval => 'Verification in Progress',
    AccountStatus.disabled => 'Access Suspended',
    AccountStatus.unauthorized => 'Unauthorized Access',
  };

  String get description => switch (this) {
    AccountStatus.active =>
      'Your account is verified and fully authorized to access all campus transportation features.',
    AccountStatus.pendingApproval =>
      'Your campus credentials are being reviewed by the Transportation Office. Approvals are normally processed within 1–2 business days.',
    AccountStatus.disabled =>
      'This campus transit profile has been deactivated. If you believe this is in error, contact the university transportation department.',
    AccountStatus.unauthorized =>
      'Your current campus role does not have authorization to view this terminal or dispatch dashboard.',
  };
}
