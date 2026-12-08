import 'package:campusride/data/models/user_role.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/complaint_model.dart';
import 'package:campusride/data/models/notification_model.dart';
import 'package:campusride/data/repositories/demo_transport_store.dart';
import 'package:campusride/features/auth/auth_controller.dart';

class AdminParentSupportPage extends StatefulWidget {
  const AdminParentSupportPage({super.key});
  @override
  State<AdminParentSupportPage> createState() => _AdminParentSupportPageState();
}

class _AdminParentSupportPageState extends State<AdminParentSupportPage> {
  final store = DemoTransportStore.instance;
  final auth = Get.find<AuthController>();
  final announcement = TextEditingController();
  @override
  void dispose() {
    announcement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Guardian Support Inbox')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Administrative announcement • shared demo feed'),
        TextField(
          controller: announcement,
          maxLength: 500,
          decoration: const InputDecoration(labelText: 'Announcement'),
        ),
        FilledButton(
          onPressed: () {
            if (announcement.text.trim().isEmpty) return;
            store.requireRole(auth.currentUser.value, UserRole.admin);
            store.tripNotice(
              'Administrative announcement',
              announcement.text.trim(),
              NotificationCategory.announcement,
            );
            announcement.clear();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Announcement published to linked guardians'),
              ),
            );
          },
          child: const Text('Publish announcement'),
        ),
        Obx(() {
          store.revision.value;
          final tickets = store.adminComplaints(auth.currentUser.value);
          return Column(
            children: [
              if (tickets.isEmpty)
                const AppEmptyState(title: 'No guardian complaints'),
              ...tickets.map(
                (t) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.subject,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(t.id),
                        Text(t.submittedAt),
                        Text(t.description),
                        const SizedBox(height: 8),
                        AppStatusBadge(
                          label: t.status.label,
                          type: t.status.badgeType,
                        ),
                        if (t.responseNote != null)
                          Text('Response: ${t.responseNote}'),
                        TextButton(
                          onPressed: () => _respond(t),
                          child: const Text('Update status & respond'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    ),
  );

  Future<void> _respond(ComplaintModel ticket) async {
    final response = TextEditingController(text: ticket.responseNote);
    var status = ticket.status;
    final key = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Respond to guardian'),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<ComplaintStatus>(
                initialValue: status,
                isExpanded: true,
                items: ComplaintStatus.values
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                    )
                    .toList(),
                onChanged: (s) => status = s!,
              ),
              TextFormField(
                controller: response,
                maxLines: 3,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Administrator response',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a response' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!key.currentState!.validate()) return;
              store.respond(
                auth.currentUser.value,
                ticket.id,
                status,
                response.text,
              );
              Navigator.pop(context);
            },
            child: const Text('Save response'),
          ),
        ],
      ),
    );
    // Wait until the closing dialog animation has released its text field.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    response.dispose();
  }
}
