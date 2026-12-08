import 'package:campusride/core/widgets/campusride_brand.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/constants/app_strings.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/features/splash/splash_controller.dart';

/// Polished splash / launch screen with smooth startup entrance animation.
class SplashPage extends GetView<SplashController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.forestGreen,
      body: SafeArea(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: 0.92 + (0.08 * value),
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CampusRideBrand(size: 112, showName: false, onDark: true),
                const SizedBox(height: AppDimensions.spacingXxl),
                Text(
                  AppStrings.appName,
                  style: AppTextStyles.displayLarge.copyWith(
                    color: AppColors.textOnPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Text(
                  AppStrings.appTagline,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textOnPrimary.withValues(alpha: 0.72),
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacing4xl),
                Obx(
                  () => AnimatedOpacity(
                    opacity: controller.isReady.value ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textOnPrimary.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingMd),
                        Flexible(
                          child: Text(
                            'Connecting campus fleet...',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textOnPrimary.withValues(
                                alpha: 0.65,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
