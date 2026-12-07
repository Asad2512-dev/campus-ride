import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/constants/app_strings.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_bottom_navigation.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_error_state.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_search_field.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/core/widgets/app_list_tile.dart';
import 'package:campusride/features/navigation_test/navigation_test_controller.dart';

/// Navigation test page that showcases all shared components.
/// Each tab demonstrates different design-system elements.
class NavigationTestPage extends GetView<NavigationTestController> {
  const NavigationTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: controller.currentTabIndex.value,
          children: const [
            _HomeTab(),
            _ComponentsTab(),
            _StatesTab(),
            _ProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => AppBottomNavigation(
          currentIndex: controller.currentTabIndex.value,
          onTap: controller.changeTab,
          items: const [
            AppBottomNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: AppStrings.home,
            ),
            AppBottomNavItem(
              icon: Icons.widgets_outlined,
              activeIcon: Icons.widgets_rounded,
              label: 'Components',
            ),
            AppBottomNavItem(
              icon: Icons.layers_outlined,
              activeIcon: Icons.layers_rounded,
              label: 'States',
            ),
            AppBottomNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: AppStrings.profile,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Home Tab ──────────────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.pagePaddingH,
                AppDimensions.spacingXxl,
                AppDimensions.pagePaddingH,
                AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good morning 👋',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXs),
                  Text('CampusRide', style: AppTextStyles.headingLarge),
                  const SizedBox(height: AppDimensions.spacingLg),
                  const AppSearchField(hint: 'Search routes, stops...'),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: AppSectionHeader(
              title: 'Quick Actions',
              actionLabel: 'See all',
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pagePaddingH,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.map_outlined,
                      label: 'Routes',
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.location_on_outlined,
                      label: 'Track Bus',
                      color: AppColors.forestGreen,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.schedule_rounded,
                      label: 'Schedule',
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppDimensions.spacingXxl),
          ),
          const SliverToBoxAdapter(
            child: AppSectionHeader(title: 'Active Buses'),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final buses = [
                (
                  'Route A — Main Campus',
                  'Arriving in 3 min',
                  StatusType.success,
                ),
                (
                  'Route B — Engineering Block',
                  'On the way',
                  StatusType.warning,
                ),
                ('Route C — Hostel Area', 'Delayed', StatusType.error),
              ];
              if (index >= buses.length) return null;
              final (title, subtitle, status) = buses[index];
              return AppListTile(
                title: title,
                subtitle: subtitle,
                leading: Container(
                  width: AppDimensions.avatarSizeMd,
                  height: AppDimensions.avatarSizeMd,
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    size: AppDimensions.iconSizeMd,
                    color: AppColors.primaryGreen,
                  ),
                ),
                trailing: AppStatusBadge(
                  label: subtitle.split(' ').last,
                  type: status,
                ),
                showDivider: index < buses.length - 1,
              );
            }, childCount: 3),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppDimensions.spacing3xl),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          Get.find<NavigationTestController>().simulateMockAction(label),
      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: AppDimensions.iconSizeXl, color: color),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(label, style: AppTextStyles.labelMedium),
          ],
        ),
      ),
    );
  }
}

// ── Components Tab ─────────────────────────────────────────────────
class _ComponentsTab extends StatelessWidget {
  const _ComponentsTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
        children: [
          const SizedBox(height: AppDimensions.spacingLg),
          Text('Components', style: AppTextStyles.headingLarge),
          const SizedBox(height: AppDimensions.spacingXs),
          Text(
            'Shared design system elements',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXxl),

          // Buttons
          Text('Buttons', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppDimensions.spacingMd),
          AppButton(label: 'Primary Button', onPressed: () {}),
          const SizedBox(height: AppDimensions.spacingMd),
          AppButton(
            label: 'Secondary Button',
            onPressed: () {},
            variant: AppButtonVariant.secondary,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppButton(
            label: 'Outlined Button',
            onPressed: () {},
            variant: AppButtonVariant.outlined,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Text',
                  onPressed: () {},
                  variant: AppButtonVariant.text,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: AppButton(
                  label: 'Destructive',
                  onPressed: () {},
                  variant: AppButtonVariant.destructive,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppButton(label: 'Loading Button', onPressed: () {}, isLoading: true),
          const SizedBox(height: AppDimensions.spacingMd),
          AppButton(
            label: 'With Icon',
            onPressed: () {},
            icon: Icons.directions_bus_rounded,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppButton(label: 'Disabled', onPressed: () {}, enabled: false),

          const SizedBox(height: AppDimensions.spacing3xl),

          // Text fields
          Text('Text Fields', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppDimensions.spacingMd),
          const AppTextField(
            label: 'Email',
            hint: 'you@university.edu',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          const AppTextField(
            label: 'Password',
            hint: 'Enter your password',
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: Icons.visibility_off_outlined,
            obscureText: true,
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          AppTextField(
            label: 'With Error',
            hint: 'Invalid input',
            errorText: 'This field is required',
            prefixIcon: Icons.person_outline_rounded,
          ),

          const SizedBox(height: AppDimensions.spacing3xl),

          // Status badges
          Text('Status Badges', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppDimensions.spacingMd),
          Wrap(
            spacing: AppDimensions.spacingSm,
            runSpacing: AppDimensions.spacingSm,
            children: const [
              AppStatusBadge(label: 'On Time', type: StatusType.success),
              AppStatusBadge(label: 'Delayed', type: StatusType.warning),
              AppStatusBadge(label: 'Cancelled', type: StatusType.error),
              AppStatusBadge(label: 'Scheduled', type: StatusType.neutral),
              AppStatusBadge(
                label: 'Active',
                type: StatusType.success,
                icon: Icons.circle,
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.spacing3xl),
        ],
      ),
    );
  }
}

// ── States Tab ─────────────────────────────────────────────────────
class _StatesTab extends StatefulWidget {
  const _StatesTab();

  @override
  State<_StatesTab> createState() => _StatesTabState();
}

class _StatesTabState extends State<_StatesTab> {
  String _currentState = 'loading';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppDimensions.spacingLg),
                Text('UI States', style: AppTextStyles.headingLarge),
                const SizedBox(height: AppDimensions.spacingXs),
                Text(
                  'Tap to preview different states',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                Wrap(
                  spacing: AppDimensions.spacingSm,
                  children: [
                    _stateChip('loading', 'Loading'),
                    _stateChip('empty', 'Empty'),
                    _stateChip('error', 'Error'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(child: _buildState()),
        ],
      ),
    );
  }

  Widget _stateChip(String key, String label) {
    final isSelected = _currentState == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _currentState = key),
      selectedColor: AppColors.primaryGreen,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.textOnPrimary : AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildState() {
    return switch (_currentState) {
      'loading' => const AppLoader(message: 'Loading bus data...'),
      'empty' => AppEmptyState(
        title: 'No buses found',
        message: 'There are no active buses on this route right now.',
        icon: Icons.directions_bus_outlined,
        actionLabel: 'Refresh',
        onAction: () =>
            Get.find<NavigationTestController>().simulateMockAction('Refresh'),
      ),
      'error' => AppErrorState(
        title: 'Connection Error',
        message:
            'Unable to load bus tracking data. Please check your '
            'connection and try again.',
        onRetry: () =>
            Get.find<NavigationTestController>().simulateMockAction('Retry'),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

// ── Profile Tab ────────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        children: [
          const SizedBox(height: AppDimensions.spacingXxl),
          // Avatar area
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: AppDimensions.avatarSizeLg / 2,
                  backgroundColor: AppColors.softMint,
                  child: Text(
                    'JD',
                    style: AppTextStyles.headingMedium.copyWith(
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                Text('Jane Doe', style: AppTextStyles.headingSmall),
                const SizedBox(height: AppDimensions.spacingXs),
                Text('jane.doe@university.edu', style: AppTextStyles.bodySmall),
                const SizedBox(height: AppDimensions.spacingSm),
                const AppStatusBadge(
                  label: 'Student',
                  type: StatusType.neutral,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXxl),
          const Divider(),
          AppListTile(
            title: 'My Routes',
            leading: const Icon(
              Icons.route_rounded,
              color: AppColors.primaryGreen,
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
            onTap: () => Get.find<NavigationTestController>()
                .simulateMockAction('My Routes'),
          ),
          AppListTile(
            title: 'Notifications',
            leading: const Icon(
              Icons.notifications_outlined,
              color: AppColors.primaryGreen,
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
            onTap: () => Get.find<NavigationTestController>()
                .simulateMockAction('Notifications'),
          ),
          AppListTile(
            title: 'Complaints',
            leading: const Icon(
              Icons.feedback_outlined,
              color: AppColors.primaryGreen,
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
            onTap: () => Get.find<NavigationTestController>()
                .simulateMockAction('Complaints'),
          ),
          AppListTile(
            title: 'Settings',
            leading: const Icon(
              Icons.settings_outlined,
              color: AppColors.primaryGreen,
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
            onTap: () => Get.find<NavigationTestController>()
                .simulateMockAction('Settings'),
          ),
          AppListTile(
            title: 'Sign Out',
            showDivider: false,
            leading: const Icon(Icons.logout_rounded, color: AppColors.error),
            onTap: () => Get.find<NavigationTestController>()
                .simulateMockAction('Sign Out'),
          ),
          const SizedBox(height: AppDimensions.spacing3xl),
          Center(
            child: Text('CampusRide v1.0.0', style: AppTextStyles.bodySmall),
          ),
          const SizedBox(height: AppDimensions.spacingXxl),
        ],
      ),
    );
  }
}
