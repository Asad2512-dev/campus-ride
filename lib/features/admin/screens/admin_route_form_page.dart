import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Reusable full-page form for commissioning or editing transit route topologies.
class AdminRouteFormPage extends StatefulWidget {
  const AdminRouteFormPage({super.key});

  @override
  State<AdminRouteFormPage> createState() => _AdminRouteFormPageState();
}

class _AdminRouteFormPageState extends State<AdminRouteFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _codeController;
  late TextEditingController _operatingHoursController;
  late TextEditingController _scheduleController;
  late TextEditingController _distanceController;
  late TextEditingController _durationController;
  late TextEditingController _descController;

  bool _showDeleteConfirm = false;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<AdminController>();
    final editing = controller.editingRoute.value;

    _nameController = TextEditingController(text: editing?.name ?? '');
    _codeController = TextEditingController(text: editing?.identifier ?? '');
    _operatingHoursController = TextEditingController(
      text: editing?.operatingHours ?? '07:30 AM – 10:30 PM',
    );
    _scheduleController = TextEditingController(
      text: editing?.schedule ?? 'Mon–Fri: 07:30 AM – 10:30 PM • Every 10 min',
    );
    _distanceController = TextEditingController(
      text: '${editing?.totalDistanceKm ?? 8.4}',
    );
    _durationController = TextEditingController(
      text: '${editing?.estimatedLoopDurationMins ?? 30}',
    );
    _descController = TextEditingController(text: editing?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _operatingHoursController.dispose();
    _scheduleController.dispose();
    _distanceController.dispose();
    _durationController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleSave(AdminController controller) async {
    if (!_formKey.currentState!.validate()) return;

    final editing = controller.editingRoute.value;
    final dist = double.tryParse(_distanceController.text.trim()) ?? 8.4;
    final dur = int.tryParse(_durationController.text.trim()) ?? 30;

    final success = await controller.saveRoute(
      id: editing?.id,
      name: _nameController.text.trim(),
      identifier: _codeController.text.trim(),
      schedule: _scheduleController.text.trim(),
      operatingHours: _operatingHoursController.text.trim(),
      description: _descController.text.trim(),
      totalDistanceKm: dist,
      estimatedLoopDurationMins: dur,
    );

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();
    final isEditing = controller.editingRoute.value != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Route Topology' : 'Commission Route'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.spacingMd,
          ),
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Route Name & Identifier
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppTextField(
                          label: 'Route Name',
                          hint: 'e.g., Blue Line Shuttle',
                          controller: _nameController,
                          prefixIcon: Icons.alt_route_rounded,
                          validator: (v) => (v == null || v.trim().length < 3)
                              ? 'Name required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        flex: 1,
                        child: AppTextField(
                          label: 'Code / ID',
                          hint: 'LINE-BL-01',
                          controller: _codeController,
                          prefixIcon: Icons.tag_rounded,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Operating Hours & Schedule
                  AppTextField(
                    label: 'Operating Hours',
                    hint: '07:30 AM – 10:30 PM',
                    controller: _operatingHoursController,
                    prefixIcon: Icons.access_time_rounded,
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  AppTextField(
                    label: 'Service Frequency / Days',
                    hint: 'Mon–Fri: Every 10 min',
                    controller: _scheduleController,
                    prefixIcon: Icons.calendar_today_outlined,
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Distance & Duration
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Loop Distance (km)',
                          hint: '8.4',
                          controller: _distanceController,
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.place_outlined,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: AppTextField(
                          label: 'Estimated Loop (mins)',
                          hint: '35',
                          controller: _durationController,
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.timer_outlined,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Description
                  AppTextField(
                    label: 'Route Description & Service Area',
                    hint:
                        'Primary trunk line connecting north residence halls to transit terminal...',
                    controller: _descController,
                    maxLines: 3,
                  ),

                  const SizedBox(height: AppDimensions.spacingXl),

                  // Submit Button
                  Obx(
                    () => AppButton(
                      label: isEditing ? 'Save Route Changes' : 'Create Route',
                      icon: Icons.check_circle_outline_rounded,
                      size: AppButtonSize.large,
                      isLoading: controller.isActionLoading.value,
                      onPressed: () => _handleSave(controller),
                    ),
                  ),

                  // Delete Route option if editing
                  if (isEditing) ...[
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

  Widget _buildDeleteSection(AdminController controller) {
    final editing = controller.editingRoute.value;
    if (editing == null) return const SizedBox.shrink();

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
                  'Decommission Route ${editing.name}?',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'This will dissolve the route topology, unassign active buses, and remove all ${editing.totalStops} associated stops.',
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
                    onPressed: () async {
                      final ok = await controller.deleteRoute(editing.id);
                      if (ok && mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return AppButton(
      label: 'Decommission Route',
      icon: Icons.delete_outline_rounded,
      variant: AppButtonVariant.destructive,
      size: AppButtonSize.medium,
      onPressed: () => setState(() => _showDeleteConfirm = true),
    );
  }
}
