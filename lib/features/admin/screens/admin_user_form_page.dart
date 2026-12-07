import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Dedicated full-page form for enrolling or editing mock users.
/// Enforces self-role protection and inline delete confirmation without modal dialogs.
class AdminUserFormPage extends StatefulWidget {
  const AdminUserFormPage({super.key});

  @override
  State<AdminUserFormPage> createState() => _AdminUserFormPageState();
}

class _AdminUserFormPageState extends State<AdminUserFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _idController;
  late TextEditingController _deptController;
  late TextEditingController _phoneController;

  late UserRole _selectedRole;
  bool _isSelfEditing = false;
  bool _showDeleteConfirm = false;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<AdminController>();
    final editing = controller.editingUser.value;

    _isSelfEditing =
        editing != null &&
        controller.currentUser != null &&
        (controller.currentUser!.id == editing.id ||
            controller.currentUser!.email == editing.email);

    _selectedRole = editing?.role ?? UserRole.student;
    _nameController = TextEditingController(text: editing?.name ?? '');
    _emailController = TextEditingController(text: editing?.email ?? '');
    _idController = TextEditingController(text: editing?.identifier ?? '');
    _deptController = TextEditingController(text: editing?.department ?? '');
    _phoneController = TextEditingController(text: editing?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _idController.dispose();
    _deptController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSave(AdminController controller) async {
    if (!_formKey.currentState!.validate()) return;

    final editing = controller.editingUser.value;

    final success = await controller.saveUser(
      id: editing?.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      role: _selectedRole,
      identifier: _idController.text.trim(),
      department: _deptController.text.trim(),
      phone: _phoneController.text.trim(),
    );

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleDelete(AdminController controller) async {
    final editing = controller.editingUser.value;
    if (editing == null) return;

    final ok = await controller.deleteUser(editing.id);
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();
    final isEditing = controller.editingUser.value != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit User Profile' : 'Enroll New User'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.spacingMd,
          ),
          children: [
            // Admin Protection Notice if self editing
            if (_isSelfEditing) ...[
              _buildSelfProtectionBanner(),
              const SizedBox(height: AppDimensions.spacingLg),
            ],

            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Full Name
                  AppTextField(
                    label: 'Full Name',
                    hint: 'e.g. Alex Rivera',
                    controller: _nameController,
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (v) {
                      if (v == null || v.trim().length < 2) {
                        return 'Please enter a valid name (min 2 characters)';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Email
                  AppTextField(
                    label: 'Campus Email',
                    hint: 'user@campusride.edu',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.mail_outline_rounded,
                    validator: (v) {
                      if (v == null || !v.contains('@') || !v.contains('.')) {
                        return 'Please enter a valid institutional email';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // User Role Selector
                  Text('Account Role', style: AppTextStyles.labelMedium),
                  const SizedBox(height: AppDimensions.spacingXs),
                  _buildRoleSelector(),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Identifier / Badge ID & Phone Row
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Identifier / ID',
                          hint: 'STU-2026-xxx',
                          controller: _idController,
                          prefixIcon: Icons.badge_outlined,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Identifier is required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: AppTextField(
                          label: 'Phone (Optional)',
                          hint: '(555) 012-3456',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Department / Faculty
                  AppTextField(
                    label: 'Department / Academic Division',
                    hint: 'e.g., Computer Science or Fleet Operations',
                    controller: _deptController,
                    prefixIcon: Icons.apartment_rounded,
                  ),

                  const SizedBox(height: AppDimensions.spacingXl),

                  // Save Action Button
                  Obx(
                    () => AppButton(
                      label: isEditing ? 'Save Changes' : 'Create User Account',
                      icon: Icons.check_circle_outline_rounded,
                      size: AppButtonSize.large,
                      isLoading: controller.isActionLoading.value,
                      onPressed: () => _handleSave(controller),
                    ),
                  ),

                  // Delete Option if editing existing non-self user
                  if (isEditing && !_isSelfEditing) ...[
                    const SizedBox(height: AppDimensions.spacingXl),
                    const Divider(color: AppColors.divider),
                    const SizedBox(height: AppDimensions.spacingMd),
                    _buildDeleteSection(controller),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.spacing3xl),
          ],
        ),
      ),
    );
  }

  Widget _buildSelfProtectionBanner() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.softMint,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.primaryGreen),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.shield_outlined,
            color: AppColors.forestGreen,
            size: 20,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Text(
              'Active Session Security: You cannot revoke or alter your own Administrator privileges from this console.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.forestGreen,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Row(
      children: UserRole.values.map((role) {
        final isSelected = _selectedRole == role;
        final isDisabled = _isSelfEditing && role != UserRole.admin;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              onTap: isDisabled
                  ? null
                  : () => setState(() => _selectedRole = role),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.forestGreen
                      : isDisabled
                      ? AppColors.disabledBackground
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.forestGreen
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      role.icon,
                      size: 18,
                      color: isSelected
                          ? Colors.white
                          : isDisabled
                          ? AppColors.disabled
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      role.displayName,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isSelected
                            ? Colors.white
                            : isDisabled
                            ? AppColors.disabled
                            : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDeleteSection(AdminController controller) {
    if (_showDeleteConfirm) {
      return Container(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Text(
                  'Confirm Account Deletion?',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'This will permanently remove this user account and revoke associated transit credentials.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    onPressed: () => setState(() => _showDeleteConfirm = false),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: AppButton(
                    label: 'Confirm Delete',
                    variant: AppButtonVariant.destructive,
                    size: AppButtonSize.small,
                    isLoading: controller.isActionLoading.value,
                    onPressed: () => _handleDelete(controller),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return AppButton(
      label: 'Delete User Account',
      icon: Icons.delete_outline_rounded,
      variant: AppButtonVariant.destructive,
      size: AppButtonSize.medium,
      onPressed: () => setState(() => _showDeleteConfirm = true),
    );
  }
}
