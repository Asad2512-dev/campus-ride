import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/constants/app_dimensions.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_section_header.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/app_text_field.dart';
import 'package:campusride/data/models/complaint_model.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Screen providing student complaint submission with inline validation and ticket history.
class HelpComplaintsScreen extends StatefulWidget {
  const HelpComplaintsScreen({super.key});

  @override
  State<HelpComplaintsScreen> createState() => _HelpComplaintsScreenState();
}

class _HelpComplaintsScreenState extends State<HelpComplaintsScreen> {
  final StudentController controller = Get.find<StudentController>();

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _subjectController;
  late final TextEditingController _descController;
  late final TextEditingController _busController;

  String _selectedCategory = 'Punctuality / Delay';
  String? _subjectError;
  String? _descError;

  final List<String> _categories = const [
    'Punctuality / Delay',
    'Driver Conduct',
    'Vehicle Maintenance / AC',
    'Lost & Found',
    'App / Tracking Issue',
    'General Inquiry',
  ];

  @override
  void initState() {
    super.initState();
    _subjectController = TextEditingController();
    _descController = TextEditingController();
    _busController = TextEditingController(text: 'Bus #04');
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descController.dispose();
    _busController.dispose();
    super.dispose();
  }

  bool _validate() {
    bool valid = true;
    setState(() {
      if (_subjectController.text.trim().isEmpty) {
        _subjectError = 'Subject line is required';
        valid = false;
      } else {
        _subjectError = null;
      }

      if (_descController.text.trim().length < 10) {
        _descError = 'Please provide at least 10 characters of detail';
        valid = false;
      } else {
        _descError = null;
      }
    });
    return valid;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_validate()) return;

    final success = await controller.submitComplaintTicket(
      category: _selectedCategory,
      subject: _subjectController.text.trim(),
      description: _descController.text.trim(),
      busNumber: _busController.text.trim(),
    );

    if (success) {
      _subjectController.clear();
      _descController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Help & Complaints')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.spacingLg,
          ),
          children: [
            // Urgent Campus Transit Hotline
            _buildHotlineBanner(),

            const SizedBox(height: AppDimensions.spacingXl),

            // Form section or inline success card
            Obx(() {
              if (controller.complaintSuccess.value) {
                return _buildInlineSuccessCard();
              }
              return _buildComplaintForm();
            }),

            const SizedBox(height: AppDimensions.spacingXl),
            const Divider(color: AppColors.divider),

            // Complaint History Section
            Obx(
              () => AppSectionHeader(
                title: 'Ticket History (${controller.complaints.length})',
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
              ),
            ),

            Obx(() {
              final list = controller.complaints;
              if (list.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingMd,
                  ),
                  child: Text(
                    'No past complaints recorded.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }

              return Column(
                children: list.map((ticket) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppDimensions.spacingMd,
                    ),
                    child: _ComplaintHistoryCard(ticket: ticket),
                  );
                }).toList(),
              );
            }),

            const SizedBox(height: AppDimensions.spacing3xl),
          ],
        ),
      ),
    );
  }

  Widget _buildHotlineBanner() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.softMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.phone_in_talk_rounded,
              color: AppColors.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Immediate Dispatch Dispatcher',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '(555) 019-2831 • Mon-Fri 7 AM - 11 PM',
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Submit an Issue or Feedback', style: AppTextStyles.titleMedium),
          const SizedBox(height: 2),
          Text(
            'Complaints are routed to the Campus Transit Dispatch Office.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),

          // Category Selector
          Text('Issue Category', style: AppTextStyles.labelLarge),
          const SizedBox(height: AppDimensions.spacingSm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(
                AppDimensions.textFieldRadius,
              ),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCategory,
                isExpanded: true,
                items: _categories.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c, style: AppTextStyles.bodyMedium),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
            ),
          ),

          const SizedBox(height: AppDimensions.spacingLg),

          // Subject Field
          AppTextField(
            controller: _subjectController,
            label: 'Subject',
            hint: 'Brief summary of the issue',
            errorText: _subjectError,
            onChanged: (_) {
              if (_subjectError != null) setState(() => _subjectError = null);
            },
          ),

          const SizedBox(height: AppDimensions.spacingLg),

          // Vehicle Number (Optional)
          AppTextField(
            controller: _busController,
            label: 'Vehicle Identifier (Optional)',
            hint: 'e.g. Bus #04',
          ),

          const SizedBox(height: AppDimensions.spacingLg),

          // Description Field
          AppTextField(
            controller: _descController,
            label: 'Description',
            hint:
                'Provide details such as stop location, time, and circumstances...',
            maxLines: 4,
            errorText: _descError,
            onChanged: (_) {
              if (_descError != null) setState(() => _descError = null);
            },
          ),

          const SizedBox(height: AppDimensions.spacingXl),

          // Submit Button
          Obx(
            () => AppButton(
              label: 'Submit Ticket',
              icon: Icons.send_rounded,
              isLoading: controller.isSubmittingComplaint.value,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineSuccessCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.softMint,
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
                color: AppColors.primaryGreen,
                size: AppDimensions.iconSizeLg,
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Text(
                  'Ticket Submitted Successfully',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.forestGreen,
                  ),
                ),
              ),
              AppStatusBadge(
                label: controller.lastSubmittedTicketId.value,
                type: StatusType.success,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            'Your complaint has been queued for investigation by Depot Fleet Operations. You will receive progress notifications as the ticket advances.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.forestGreen,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          AppButton(
            label: 'Submit Another Ticket',
            variant: AppButtonVariant.outlined,
            size: AppButtonSize.small,
            onPressed: controller.resetComplaintForm,
          ),
        ],
      ),
    );
  }
}

class _ComplaintHistoryCard extends StatelessWidget {
  const _ComplaintHistoryCard({required this.ticket});

  final ComplaintModel ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ticket.id,
                style: AppTextStyles.labelSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.forestGreen,
                ),
              ),
              AppStatusBadge(
                label: ticket.status.label,
                type: ticket.status.badgeType,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(ticket.subject, style: AppTextStyles.titleSmall),
          const SizedBox(height: 2),
          Text(
            'Category: ${ticket.category} • ${ticket.submittedAt}',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            ticket.description,
            style: AppTextStyles.bodySmall.copyWith(height: 1.35),
          ),
          if (ticket.responseNote != null) ...[
            const SizedBox(height: AppDimensions.spacingSm),
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingSm),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.reply_rounded,
                    size: AppDimensions.iconSizeSm,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: AppDimensions.spacingXs),
                  Expanded(
                    child: Text(
                      ticket.responseNote!,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 11,
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
