import 'package:flutter/material.dart';
import 'package:campusride/core/constants/app_colors.dart';

/// One shared brand asset for welcome, authentication and splash screens.
class CampusRideBrand extends StatelessWidget {
  const CampusRideBrand({
    super.key,
    this.size = 72,
    this.showName = true,
    this.onDark = false,
  });

  final double size;
  final bool showName;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          image: true,
          label: 'CampusRide logo',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.24),
            child: Image.asset(
              'assets/branding/campusride-logo.png',
              width: size,
              height: size,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              filterQuality: FilterQuality.high,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
            ),
          ),
        ),
        if (showName) ...[
          const SizedBox(height: 12),
          Text(
            'CampusRide',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: onDark ? Colors.white : AppColors.forestGreen,
            ),
          ),
        ],
      ],
    );
  }
}
