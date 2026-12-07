import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';

/// A semantic status chip / badge.
enum StatusType { success, warning, error, neutral }

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    this.type = StatusType.neutral,
    this.icon,
  });

  final String label;
  final StatusType type;
  final IconData? icon;

  Color get _backgroundColor => switch (type) {
    StatusType.success => AppColors.successLight,
    StatusType.warning => AppColors.warningLight,
    StatusType.error => AppColors.errorLight,
    StatusType.neutral => AppColors.softMint,
  };

  Color get _foregroundColor => switch (type) {
    StatusType.success => AppColors.success,
    StatusType.warning => AppColors.warning,
    StatusType.error => AppColors.error,
    StatusType.neutral => AppColors.forestGreen,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingXs,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppDimensions.iconSizeSm, color: _foregroundColor),
            const SizedBox(width: AppDimensions.spacingXs),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: _foregroundColor,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
