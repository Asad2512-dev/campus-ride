import 'package:campusride/core/widgets/campusride_brand.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/account_status.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/features/auth/account_status_controller.dart';

/// Screen displaying pending approval, disabled account, or unauthorized access states.
class AccountStatusPage extends GetView<AccountStatusController> {
  const AccountStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: controller.backToWelcome,
          tooltip: 'Back to Welcome',
        ),
        title: const Text('Account Status'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.spacingLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: CampusRideBrand(size: 56)),
              const SizedBox(height: AppDimensions.spacingXl),
              // Interactive status selector
              Text(
                'Account Status Preview',
                style: AppTextStyles.labelSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Obx(
                () => Wrap(
                  spacing: AppDimensions.spacingSm,
                  runSpacing: AppDimensions.spacingXs,
                  children: [
                    _StatusSelectorChip(
                      label: 'Pending Approval',
                      isSelected:
                          controller.activeStatus.value ==
                          AccountStatus.pendingApproval,
                      onTap: () => controller.switchStatus(
                        AccountStatus.pendingApproval,
                      ),
                    ),
                    _StatusSelectorChip(
                      label: 'Disabled',
                      isSelected:
                          controller.activeStatus.value ==
                          AccountStatus.disabled,
                      onTap: () =>
                          controller.switchStatus(AccountStatus.disabled),
                    ),
                    _StatusSelectorChip(
                      label: 'Unauthorized',
                      isSelected:
                          controller.activeStatus.value ==
                          AccountStatus.unauthorized,
                      onTap: () =>
                          controller.switchStatus(AccountStatus.unauthorized),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),
              const SizedBox(height: AppDimensions.spacingXl),

              // Dynamic status content
              Obx(
                () =>
                    _buildStatusContent(context, controller.activeStatus.value),
              ),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusContent(BuildContext context, AccountStatus status) {
    return switch (status) {
      AccountStatus.pendingApproval => _PendingApprovalView(
        onSimulateApproval: controller.simulateApproval,
        onSignOut: controller.switchAccountOrSignOut,
      ),
      AccountStatus.disabled => _DisabledAccountView(
        onSwitchAccount: controller.switchAccountOrSignOut,
        onBack: controller.backToWelcome,
      ),
      AccountStatus.unauthorized => _UnauthorizedAccessView(
        onSwitchToAdmin: () =>
            controller.authController.signInWithDemoRole(UserRole.admin),
        onBack: controller.backToWelcome,
      ),
      AccountStatus.active => _ActivePlaceholderView(
        onContinue: controller.backToWelcome,
      ),
    };
  }
}

class _StatusSelectorChip extends StatelessWidget {
  const _StatusSelectorChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.forestGreen,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: isSelected ? AppColors.forestGreen : AppColors.border,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        color: isSelected ? AppColors.textOnPrimary : AppColors.textPrimary,
      ),
    );
  }
}

// ── State 1: Pending Approval View ──────────────────────────────────────────
class _PendingApprovalView extends StatelessWidget {
  const _PendingApprovalView({
    required this.onSimulateApproval,
    required this.onSignOut,
  });

  final VoidCallback onSimulateApproval;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.warningLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_top_rounded,
              size: 40,
              color: AppColors.warning,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingLg),

        const AppStatusBadge(
          label: 'Verification Pending',
          type: StatusType.warning,
          icon: Icons.access_time_rounded,
        ),
        const SizedBox(height: AppDimensions.spacingMd),

        Text(
          'Account Under Review',
          style: AppTextStyles.headingLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Text(
          'Your registration was submitted to the University Transportation Office. Accounts require administrative clearance before granting live shuttle telemetry access.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: AppDimensions.spacingXl),

        // Context details
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _DetailRow(label: 'Application ID', value: 'APP-2026-9042'),
              const Divider(height: AppDimensions.spacingLg),
              _DetailRow(
                label: 'Submitted Role',
                value: 'Student Shuttle Passenger',
              ),
              const Divider(height: AppDimensions.spacingLg),
              _DetailRow(
                label: 'Review Queue',
                value: 'Campus Verification Desk',
              ),
              const Divider(height: AppDimensions.spacingLg),
              _DetailRow(label: 'Estimated Wait', value: '1–2 business days'),
            ],
          ),
        ),

        const SizedBox(height: AppDimensions.spacingXxl),

        AppButton(
          label: 'Simulate Admin Approval',
          icon: Icons.check_circle_outline_rounded,
          onPressed: onSimulateApproval,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        AppButton(
          label: 'Sign Out',
          variant: AppButtonVariant.outlined,
          onPressed: onSignOut,
        ),
      ],
    );
  }
}

// ── State 2: Disabled Account View ──────────────────────────────────────────
class _DisabledAccountView extends StatelessWidget {
  const _DisabledAccountView({
    required this.onSwitchAccount,
    required this.onBack,
  });

  final VoidCallback onSwitchAccount;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.errorLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.block_rounded,
              size: 40,
              color: AppColors.error,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingLg),

        const AppStatusBadge(
          label: 'Account Deactivated',
          type: StatusType.error,
          icon: Icons.cancel_outlined,
        ),
        const SizedBox(height: AppDimensions.spacingMd),

        Text(
          'Access Suspended',
          style: AppTextStyles.headingLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Text(
          'This campus transit profile has been deactivated by administration. Live route telemetry and dispatch privileges are currently disabled for this user.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: AppDimensions.spacingXl),

        // Help & Support box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Resolution & Appeals', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                'If you believe this deactivation was performed in error or if your campus enrollment has been renewed:',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Row(
                children: [
                  const Icon(
                    Icons.mail_outline_rounded,
                    size: AppDimensions.iconSizeSm,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Text(
                    'transit-appeals@university.edu',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.forestGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: AppDimensions.iconSizeSm,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Text(
                    'Transit Services, Bosan Road, Multan',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: AppDimensions.spacingXxl),

        AppButton(
          label: 'Switch to Active Demo Account',
          icon: Icons.switch_account_rounded,
          onPressed: onSwitchAccount,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        AppButton(
          label: 'Return to Welcome',
          variant: AppButtonVariant.outlined,
          onPressed: onBack,
        ),
      ],
    );
  }
}

// ── State 3: Unauthorized Access View ───────────────────────────────────────
class _UnauthorizedAccessView extends StatelessWidget {
  const _UnauthorizedAccessView({
    required this.onSwitchToAdmin,
    required this.onBack,
  });

  final VoidCallback onSwitchToAdmin;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.errorLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.gpp_bad_rounded,
              size: 40,
              color: AppColors.error,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingLg),

        const AppStatusBadge(
          label: 'Access Restricted',
          type: StatusType.error,
          icon: Icons.lock_outline_rounded,
        ),
        const SizedBox(height: AppDimensions.spacingMd),

        Text(
          'Unauthorized Role',
          style: AppTextStyles.headingLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Text(
          'Your active credentials do not have administrative clearance to access this terminal. Only designated Campus Dispatchers and Fleet Managers are authorized.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: AppDimensions.spacingXl),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _DetailRow(
                label: 'Required Permission',
                value: 'ROLE_DISPATCH_ADMIN',
              ),
              const Divider(height: AppDimensions.spacingLg),
              _DetailRow(
                label: 'Your Current Role',
                value: 'Student / Unverified Visitor',
              ),
              const Divider(height: AppDimensions.spacingLg),
              _DetailRow(
                label: 'Security Flag',
                value: 'Terminal Access Denied',
              ),
            ],
          ),
        ),

        const SizedBox(height: AppDimensions.spacingXxl),

        AppButton(
          label: 'Switch to Admin Demo (Dr. Clara Chen)',
          icon: Icons.admin_panel_settings_rounded,
          onPressed: onSwitchToAdmin,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        AppButton(
          label: 'Return to Welcome',
          variant: AppButtonVariant.outlined,
          onPressed: onBack,
        ),
      ],
    );
  }
}

// ── State 4: Active placeholder view ────────────────────────────────────────
class _ActivePlaceholderView extends StatelessWidget {
  const _ActivePlaceholderView({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.successLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_outline_rounded,
              size: 40,
              color: AppColors.primaryGreen,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        const AppStatusBadge(label: 'Account Active', type: StatusType.success),
        const SizedBox(height: AppDimensions.spacingMd),
        Text(
          'Account is in Good Standing',
          style: AppTextStyles.headingLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Text(
          'This account has full clearance for campus shuttle tracking and services.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.spacingXxl),
        AppButton(label: 'Continue to Welcome', onPressed: onContinue),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
