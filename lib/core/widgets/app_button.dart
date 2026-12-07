import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';

/// Button variants used across CampusRide.
enum AppButtonVariant { primary, secondary, outlined, text, destructive }

/// Button sizes.
enum AppButtonSize { small, medium, large }

/// A consistent button component supporting multiple variants and sizes.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isExpanded = true,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;
  final bool enabled;

  double get _height => switch (size) {
    AppButtonSize.small => AppDimensions.buttonHeightSm,
    AppButtonSize.medium => AppDimensions.buttonHeight,
    AppButtonSize.large => AppDimensions.buttonHeightLg,
  };

  TextStyle get _textStyle => switch (size) {
    AppButtonSize.small => AppTextStyles.buttonSmall,
    _ => AppTextStyles.button,
  };

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = (enabled && !isLoading) ? onPressed : null;

    final child = isLoading
        ? SizedBox(
            width: AppDimensions.iconSizeMd,
            height: AppDimensions.iconSizeMd,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color:
                  variant == AppButtonVariant.primary ||
                      variant == AppButtonVariant.destructive
                  ? AppColors.textOnPrimary
                  : AppColors.primaryGreen,
            ),
          )
        : Row(
            mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppDimensions.iconSizeMd),
                const SizedBox(width: AppDimensions.spacingSm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final minimumSize = Size(isExpanded ? double.infinity : 0, _height);

    return switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: minimumSize,
          textStyle: _textStyle,
        ),
        child: child,
      ),
      AppButtonVariant.secondary => ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: minimumSize,
          backgroundColor: AppColors.softMint,
          foregroundColor: AppColors.primaryGreen,
          textStyle: _textStyle,
        ),
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: minimumSize,
          textStyle: _textStyle,
        ),
        child: child,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: effectiveOnPressed,
        style: TextButton.styleFrom(
          minimumSize: minimumSize,
          textStyle: _textStyle,
        ),
        child: child,
      ),
      AppButtonVariant.destructive => ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: minimumSize,
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.textOnPrimary,
          textStyle: _textStyle,
        ),
        child: child,
      ),
    };
  }
}
