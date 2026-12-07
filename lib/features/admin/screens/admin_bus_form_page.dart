import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/features/admin/admin_controller.dart';

/// Reusable full-page form for enrolling or updating bus specifications and route links.
class AdminBusFormPage extends StatefulWidget {
  const AdminBusFormPage({super.key});

  @override
  State<AdminBusFormPage> createState() => _AdminBusFormPageState();
}

class _AdminBusFormPageState extends State<AdminBusFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _busNumberController;
  late TextEditingController _plateController;
  late TextEditingController _capacityController;
  late TextEditingController _modelController;
  late TextEditingController _driverController;

  late BusStatus _status;
  String _assignedRouteId = '';
  String _assignedRouteName = 'Unassigned';
  bool _isAirConditioned = true;
  bool _isWheelchairAccessible = true;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<AdminController>();
    final editing = controller.editingBus.value;

    _busNumberController = TextEditingController(
      text: editing?.busNumber ?? '',
    );
    _plateController = TextEditingController(text: editing?.plateNumber ?? '');
    _capacityController = TextEditingController(
      text: '${editing?.capacityTotal ?? 36}',
    );
    _modelController = TextEditingController(
      text: editing?.modelYear ?? '2024 Lion Electric Transit',
    );
    _driverController = TextEditingController(
      text: editing?.driverName ?? 'Unassigned',
    );

    _status = editing?.status ?? BusStatus.atTerminal;
    _assignedRouteId = editing?.assignedRouteId ?? '';
    _assignedRouteName = editing?.assignedRouteName ?? 'Unassigned';
    _isAirConditioned = editing?.isAirConditioned ?? true;
    _isWheelchairAccessible = editing?.isWheelchairAccessible ?? true;
  }

  @override
  void dispose() {
    _busNumberController.dispose();
    _plateController.dispose();
    _capacityController.dispose();
    _modelController.dispose();
    _driverController.dispose();
    super.dispose();
  }

  Future<void> _handleSave(AdminController controller) async {
    if (!_formKey.currentState!.validate()) return;

    final editing = controller.editingBus.value;
    final cap = int.tryParse(_capacityController.text.trim()) ?? 36;

    final success = await controller.saveBus(
      id: editing?.id,
      busNumber: _busNumberController.text.trim(),
      plateNumber: _plateController.text.trim(),
      capacityTotal: cap,
      assignedRouteId: _assignedRouteId,
      assignedRouteName: _assignedRouteName,
      driverName: _driverController.text.trim(),
      status: _status,
      modelYear: _modelController.text.trim(),
      isAirConditioned: _isAirConditioned,
      isWheelchairAccessible: _isWheelchairAccessible,
    );

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();
    final isEditing = controller.editingBus.value != null;
    final routes = controller.routes;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Vehicle Info' : 'Enroll New Bus'),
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
                  // Bus Number & Plate
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Bus Number',
                          hint: 'e.g. Bus #20',
                          controller: _busNumberController,
                          prefixIcon: Icons.directions_bus_outlined,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: AppTextField(
                          label: 'License Plate',
                          hint: 'CP-SH-520',
                          controller: _plateController,
                          prefixIcon: Icons.pin_outlined,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Capacity & Model
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: AppTextField(
                          label: 'Capacity',
                          hint: 'Seats',
                          controller: _capacityController,
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.airline_seat_recline_normal_rounded,
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            if (n == null || n <= 0) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        flex: 2,
                        child: AppTextField(
                          label: 'Make & Model Year',
                          hint: '2024 Lion Electric',
                          controller: _modelController,
                          prefixIcon: Icons.speed_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Assigned Route Dropdown
                  Text('Assigned Route', style: AppTextStyles.labelMedium),
                  const SizedBox(height: AppDimensions.spacingXs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusMd,
                      ),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _assignedRouteId.isEmpty
                            ? null
                            : _assignedRouteId,
                        hint: const Text('Unassigned (Spare Depot Asset)'),
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem<String>(
                            value: '',
                            child: Text('Unassigned (Spare / Standby)'),
                          ),
                          ...routes.map((r) {
                            return DropdownMenuItem<String>(
                              value: r.id,
                              child: Text('${r.name} (${r.identifier})'),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _assignedRouteId = val ?? '';
                            if (_assignedRouteId.isEmpty) {
                              _assignedRouteName = 'Unassigned';
                            } else {
                              final matched = routes.firstWhere(
                                (r) => r.id == _assignedRouteId,
                              );
                              _assignedRouteName = matched.name;
                            }
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Assigned Driver
                  AppTextField(
                    label: 'Assigned Driver Operator',
                    hint: 'Marcus Vance or Unassigned',
                    controller: _driverController,
                    prefixIcon: Icons.badge_outlined,
                  ),

                  const SizedBox(height: AppDimensions.spacingMd),

                  // Service Status Selector
                  Text('Operational Status', style: AppTextStyles.labelMedium),
                  const SizedBox(height: AppDimensions.spacingXs),
                  _buildStatusSelector(),

                  const SizedBox(height: AppDimensions.spacingLg),

                  // Equipment Checkboxes
                  SwitchListTile.adaptive(
                    title: const Text('Climate Controlled / Air Conditioned'),
                    value: _isAirConditioned,
                    activeTrackColor: AppColors.primaryGreen,
                    onChanged: (v) => setState(() => _isAirConditioned = v),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile.adaptive(
                    title: const Text('ADA Wheelchair Ramp Accessible'),
                    value: _isWheelchairAccessible,
                    activeTrackColor: AppColors.primaryGreen,
                    onChanged: (v) =>
                        setState(() => _isWheelchairAccessible = v),
                    contentPadding: EdgeInsets.zero,
                  ),

                  const SizedBox(height: AppDimensions.spacingXl),

                  // Submit Button
                  Obx(
                    () => AppButton(
                      label: isEditing
                          ? 'Update Vehicle Info'
                          : 'Enroll Vehicle',
                      icon: Icons.check_circle_outline_rounded,
                      size: AppButtonSize.large,
                      isLoading: controller.isActionLoading.value,
                      onPressed: () => _handleSave(controller),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.spacing3xl),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSelector() {
    return Row(
      children: [BusStatus.onRoute, BusStatus.atTerminal, BusStatus.maintenance]
          .map((st) {
            final isSelected = _status == st;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: InkWell(
                  onTap: () => setState(() => _status = st),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.forestGreen
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusMd,
                      ),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.forestGreen
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      st.label,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            );
          })
          .toList(),
    );
  }
}
