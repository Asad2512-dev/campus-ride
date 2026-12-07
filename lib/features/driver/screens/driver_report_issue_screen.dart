import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/features/driver/driver_controller.dart';

/// Screen enabling transit drivers to dispatch operational issue reports,
/// breakdowns, route obstructions, and transit delays directly to dispatch.
class DriverReportIssueScreen extends StatefulWidget {
  const DriverReportIssueScreen({super.key});

  @override
  State<DriverReportIssueScreen> createState() =>
      _DriverReportIssueScreenState();
}

class _DriverReportIssueScreenState extends State<DriverReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController(
    text: 'Science Complex Stop',
  );
  final _busController = TextEditingController(text: 'Bus 12');

  String _selectedCategory = 'Route Obstruction';
  DriverIssueSeverity _selectedSeverity = DriverIssueSeverity.medium;

  final List<String> _categories = [
    'Route Obstruction',
    'Mechanical / Breakdown',
    'Traffic Delay',
    'Passenger Incident',
    'Weather Hazard',
    'Other Operational Issue',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _busController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(DriverController controller) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await controller.submitIssueReport(
      category: _selectedCategory,
      severity: _selectedSeverity,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      vehicleNumber: _busController.text.trim(),
      location: _locationController.text.trim(),
    );

    if (success && mounted) {
      _titleController.clear();
      _descriptionController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DriverController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Report an Issue')),
      body: SafeArea(
        child: Obx(() {
          final isSubmitted = controller.issueSuccess.value;
          final lastId = controller.lastSubmittedIssueId.value;
          final reports = controller.issueReports;

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.spacingMd,
            ),
            children: [
              // Inline Success Feedback Banner if submitted
              if (isSubmitted) ...[
                _buildSuccessFeedbackBanner(controller, lastId),
                const SizedBox(height: AppDimensions.spacingLg),
              ] else ...[
                // Notice banner
                _buildDispatchNotice(),
                const SizedBox(height: AppDimensions.spacingLg),

                // Report Form
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Dropdown
                      Text('Issue Category', style: AppTextStyles.labelMedium),
                      const SizedBox(height: AppDimensions.spacingXs),
                      _buildCategoryDropdown(),

                      const SizedBox(height: AppDimensions.spacingMd),

                      // Severity Selector
                      Text('Severity Level', style: AppTextStyles.labelMedium),
                      const SizedBox(height: AppDimensions.spacingXs),
                      _buildSeveritySelector(),

                      const SizedBox(height: AppDimensions.spacingMd),

                      // Title field
                      AppTextField(
                        label: 'Issue Summary',
                        hint: 'e.g., Construction blocking north shuttle bay',
                        controller: _titleController,
                        prefixIcon: Icons.title_rounded,
                        validator: (v) {
                          if (v == null || v.trim().length < 4) {
                            return 'Please provide a clear title (min 4 characters)';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppDimensions.spacingMd),

                      // Location & Vehicle row
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Location / Stop',
                              hint: 'Stop or cross street',
                              controller: _locationController,
                              prefixIcon: Icons.place_outlined,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Location is required'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.spacingMd),
                          Expanded(
                            child: AppTextField(
                              label: 'Vehicle ID',
                              hint: 'e.g. Bus 12',
                              controller: _busController,
                              prefixIcon: Icons.directions_bus_outlined,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Vehicle is required'
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppDimensions.spacingMd),

                      // Description
                      AppTextField(
                        label: 'Detailed Description',
                        hint:
                            'Describe the obstruction, vehicle defect, or delay in detail for dispatchers...',
                        controller: _descriptionController,
                        maxLines: 4,
                        validator: (v) {
                          if (v == null || v.trim().length < 8) {
                            return 'Please provide more details (min 8 characters)';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppDimensions.spacingXl),

                      // Submit Button
                      AppButton(
                        label: 'Dispatch Report to Operations',
                        icon: Icons.send_rounded,
                        size: AppButtonSize.large,
                        isLoading: controller.isSubmittingIssue.value,
                        onPressed: () => _handleSubmit(controller),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppDimensions.spacingXl),
              const Divider(color: AppColors.divider),

              // Recent Reports List
              AppSectionHeader(
                title: 'Dispatched Reports (${reports.length})',
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
              ),

              if (reports.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppDimensions.spacingLg),
                  alignment: Alignment.center,
                  child: Text(
                    'No reported issues on record for this shift.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else
                ...reports.map(_buildReportCard),

              const SizedBox(height: AppDimensions.spacing3xl),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildDispatchNotice() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.headset_mic_rounded,
            size: 20,
            color: AppColors.forestGreen,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Text(
              'Dispatches are immediately posted to Central Campus Operations and visible to route managers.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCategory,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down_rounded),
          items: _categories.map((c) {
            return DropdownMenuItem<String>(
              value: c,
              child: Text(c, style: AppTextStyles.bodyMedium),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() => _selectedCategory = val);
            }
          },
        ),
      ),
    );
  }

  Widget _buildSeveritySelector() {
    return Row(
      children: DriverIssueSeverity.values.map((sev) {
        final isSelected = _selectedSeverity == sev;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              onTap: () => setState(() => _selectedSeverity = sev),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? sev.color.withValues(alpha: 0.12)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: isSelected ? sev.color : AppColors.border,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      sev.label,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isSelected ? sev.color : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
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

  Widget _buildSuccessFeedbackBanner(
    DriverController controller,
    String reportId,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.primaryGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.forestGreen,
                size: 24,
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Text(
                  'Issue Dispatched Successfully',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestGreen,
                  ),
                ),
              ),
              AppStatusBadge(
                label: reportId.isNotEmpty ? reportId : 'SUBMITTED',
                type: StatusType.success,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            'Your incident report has been registered in the operational queue. Central dispatch has been alerted.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppButton(
            label: 'Submit Another Issue Report',
            icon: Icons.add_rounded,
            variant: AppButtonVariant.outlined,
            size: AppButtonSize.small,
            onPressed: controller.resetIssueForm,
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(DriverIssueReportModel report) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${report.id} • ${report.reportedAt}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppStatusBadge(
                label: report.severity.label,
                type: report.severity.badgeType,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            report.title,
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            report.description,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.place_outlined,
                size: 13,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${report.location} • ${report.vehicleNumber}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppStatusBadge(
                label: report.status.label,
                type: report.status.badgeType,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
