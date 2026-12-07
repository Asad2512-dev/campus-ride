import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';

/// Full-page or inline loading indicator.
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.message,
    this.fullPage = true,
    this.size = 32.0,
  });

  final String? message;
  final bool fullPage;
  final double size;

  @override
  Widget build(BuildContext context) {
    final indicator = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: const CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primaryGreen,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: AppDimensions.spacingLg),
          Text(
            message!,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );

    if (!fullPage) return indicator;

    return Center(child: indicator);
  }
}
