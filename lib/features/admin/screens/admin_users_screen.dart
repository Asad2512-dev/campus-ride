import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_loader.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Screen 2: User directory, searchable by name, email, or identifier,
/// filterable by role, with routing to dedicated add/edit workflows.
class AdminUsersScreen extends GetView<AdminController> {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('User Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded),
            tooltip: 'Add New User',
            onPressed: () => controller.goToUserForm(),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader(message: 'Loading user registry...');
          }

          final users = controller.filteredUsers;
          final totalCount = controller.users.length;

          return Column(
            children: [
              // Search & Role Filter Header
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
                child: Column(
                  children: [
                    AppTextField(
                      hint: 'Search by name, email, or ID...',
                      prefixIcon: Icons.search_rounded,
                      onChanged: (val) =>
                          controller.userSearchQuery.value = val,
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    _buildRoleFilterChips(),
                  ],
                ),
              ),

              const Divider(height: 1, color: AppColors.divider),

              // User Count Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: AppDimensions.spacingSm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Showing ${users.length} of $totalCount Users',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // User List or Empty State
              Expanded(
                child: users.isEmpty
                    ? AppEmptyState(
                        title: 'No Users Found',
                        message:
                            'No user accounts match your active search or role filter.',
                        icon: Icons.person_off_rounded,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.pagePaddingH,
                          vertical: AppDimensions.spacingXs,
                        ),
                        itemCount: users.length,
                        separatorBuilder: (_, index) =>
                            const Divider(height: 1, color: AppColors.divider),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return _buildUserRow(user);
                        },
                      ),
              ),
            ],
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        tooltip: 'Enroll New User',
        onPressed: () => controller.goToUserForm(),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildRoleFilterChips() {
    return Obx(() {
      final selectedRole = controller.userRoleFilter.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(
              label: 'All Roles',
              isSelected: selectedRole == null,
              onTap: () => controller.userRoleFilter.value = null,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            _buildFilterChip(
              label: 'Students',
              isSelected: selectedRole == UserRole.student,
              onTap: () => controller.userRoleFilter.value = UserRole.student,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            _buildFilterChip(
              label: 'Drivers',
              isSelected: selectedRole == UserRole.driver,
              onTap: () => controller.userRoleFilter.value = UserRole.driver,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            _buildFilterChip(
              label: 'Admins',
              isSelected: selectedRole == UserRole.admin,
              onTap: () => controller.userRoleFilter.value = UserRole.admin,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.forestGreen : AppColors.background,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          border: Border.all(
            color: isSelected ? AppColors.forestGreen : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildUserRow(UserModel user) {
    return InkWell(
      onTap: () => controller.goToUserForm(user),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingMd),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: user.role == UserRole.admin
                  ? AppColors.forestGreen
                  : user.role == UserRole.driver
                  ? AppColors.primaryGreen
                  : AppColors.softMint,
              child: Text(
                user.initials,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: user.role == UserRole.student
                      ? AppColors.forestGreen
                      : Colors.white,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.name,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      AppStatusBadge(
                        label: user.role.displayName,
                        type: user.role == UserRole.admin
                            ? StatusType.neutral
                            : user.role == UserRole.driver
                            ? StatusType.warning
                            : StatusType.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${user.email} • ${user.identifier.isNotEmpty ? user.identifier : "No ID"}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
