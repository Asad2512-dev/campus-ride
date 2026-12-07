import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/notification_model.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Screen displaying student transit advisories, arrival alarms, and delay updates.
class NotificationsScreen extends GetView<StudentController> {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          Obx(() {
            if (controller.unreadNotificationsCount == 0) {
              return const SizedBox.shrink();
            }
            return TextButton(
              onPressed: controller.markAllNotificationsAsRead,
              child: Text(
                'Mark all read',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Category filter chips
            _buildCategoryFilters(),

            const SizedBox(height: AppDimensions.spacingSm),

            // Notification List
            Expanded(
              child: Obx(() {
                final list = controller.filteredNotifications;

                if (list.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'No Notifications',
                    message:
                        'There are no advisories in the selected category right now.',
                    actionLabel: 'Show All Alerts',
                    onAction: () => controller.setNotificationFilter(
                      NotificationCategory.all,
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.pagePaddingH,
                    vertical: AppDimensions.spacingMd,
                  ),
                  itemCount: list.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimensions.spacingSm),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    return _NotificationCard(
                      item: item,
                      onTap: () => controller.markNotificationAsRead(item.id),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pagePaddingH,
        vertical: AppDimensions.spacingSm,
      ),
      child: Obx(
        () => Row(
          children: NotificationCategory.values.map((cat) {
            final isSelected =
                controller.selectedNotificationFilter.value == cat;
            return Padding(
              padding: const EdgeInsets.only(right: AppDimensions.spacingSm),
              child: ChoiceChip(
                label: Text(cat.label),
                selected: isSelected,
                selectedColor: AppColors.forestGreen,
                backgroundColor: AppColors.surface,
                side: BorderSide(
                  color: isSelected ? AppColors.forestGreen : AppColors.border,
                ),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.textOnPrimary
                      : AppColors.textPrimary,
                ),
                onSelected: (_) => controller.setNotificationFilter(cat),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item, required this.onTap});

  final NotificationModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: item.isRead ? AppColors.background : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(
            color: item.isRead
                ? AppColors.border
                : AppColors.primaryGreen.withValues(alpha: 0.35),
            width: item.isRead ? 1.0 : 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Icon Badge
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: item.category.iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.category.icon,
                size: AppDimensions.iconSizeMd,
                color: item.category.iconColor,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),

            // Message text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: item.isRead
                                ? FontWeight.w600
                                : FontWeight.w700,
                            color: item.isRead
                                ? AppColors.textSecondary
                                : AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!item.isRead) ...[
                        const SizedBox(width: AppDimensions.spacingXs),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.message,
                    style: AppTextStyles.bodySmall.copyWith(
                      height: 1.35,
                      color: item.isRead
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingSm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.timestamp,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      AppStatusBadge(
                        label: item.category.label,
                        type: item.category.badgeType,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
