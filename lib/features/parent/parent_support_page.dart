import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/features/parent/parent_controller.dart';

class ParentSupportPage extends StatefulWidget {
  const ParentSupportPage({super.key});
  @override
  State<ParentSupportPage> createState() => _ParentSupportPageState();
}

class _ParentSupportPageState extends State<ParentSupportPage> {
  final c = Get.find<ParentController>();
  final description = TextEditingController();
  final form = GlobalKey<FormState>();
  late String childId = c.selectedId.value;
  String category = 'Safety';
  String? result;
  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Complaints & Support')),
    body: SafeArea(
      child: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Contact campus dispatch through a support ticket. Demo tickets are shared with the Admin inbox.',
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: childId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Linked child'),
              items: c.children
                  .map(
                    (child) => DropdownMenuItem(
                      value: child.studentId,
                      child: Text(child.student.name),
                    ),
                  )
                  .toList(),
              onChanged: (v) => childId = v!,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: category,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                'Safety',
                'Driver conduct',
                'Delay',
                'Route',
                'Other',
              ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => category = v!,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: description,
              minLines: 4,
              maxLines: 8,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v?.trim().length ?? 0) < 10
                  ? 'Enter at least 10 characters'
                  : null,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Submit complaint',
              onPressed: () {
                if (!form.currentState!.validate()) return;
                try {
                  c.store.submit(
                    c.auth.currentUser.value,
                    childId,
                    category,
                    description.text,
                  );
                  description.clear();
                  setState(
                    () => result = 'Complaint submitted to campus dispatch.',
                  );
                } catch (_) {
                  setState(() => result = 'Unable to submit. Please retry.');
                }
              },
            ),
            if (result != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(result!),
              ),
            const SizedBox(height: 24),
            Text(
              'Submitted complaints',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Obx(() {
              c.store.revision.value;
              final tickets = c.store.complaints(c.auth.currentUser.value);
              return Column(
                children: [
                  if (tickets.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No complaints submitted yet.'),
                    ),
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
                            const SizedBox(height: 8),
                            AppStatusBadge(
                              label: t.status.label,
                              type: t.status.badgeType,
                            ),
                            const SizedBox(height: 8),
                            Text(t.description),
                            Text(t.submittedAt),
                            Text('Ticket: ${t.id}'),
                            if (t.responseNote != null)
                              Text('Administrator: ${t.responseNote}'),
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
      ),
    ),
  );
}
