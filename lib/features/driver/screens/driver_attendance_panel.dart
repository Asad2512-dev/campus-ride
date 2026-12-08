import 'package:campusride/data/models/notification_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/data/models/parent_student.dart';
import 'package:campusride/data/repositories/demo_transport_store.dart';
import 'package:campusride/features/driver/driver_controller.dart';

class DriverAttendancePanel extends GetView<DriverController> {
  const DriverAttendancePanel({super.key});
  @override
  Widget build(BuildContext context) {
    final store = DemoTransportStore.instance;
    return Obx(() {
      store.revision.value;
      final active = controller.activeTrip.value?.isActive == true;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Student attendance',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Text(
                'Assigned roster • Updates are shared with linked guardians.',
              ),
              if (!active) const Text('Start the trip to record attendance.'),
              ...store
                  .roster(controller.currentUser)
                  .map(
                    (child) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${child.student.name} • ${child.student.identifier}',
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              for (final status in [
                                JourneyStatus.pickedUp,
                                JourneyStatus.absent,
                                JourneyStatus.droppedOff,
                              ])
                                OutlinedButton(
                                  onPressed: !active
                                      ? null
                                      : () async {
                                          try {
                                            await store.record(
                                              controller.currentUser,
                                              child.studentId,
                                              status,
                                            );
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '${child.student.name}: ${status.label}',
                                                  ),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    e.toString().replaceFirst(
                                                      'Bad state: ',
                                                      '',
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                  child: Text(status.label),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              if (active)
                TextButton.icon(
                  icon: const Icon(Icons.schedule),
                  label: const Text('Report trip delay'),
                  onPressed: () async {
                    await store.driver.setDelayed(true);
                    store.tripNotice(
                      'Trip delayed',
                      'Assigned shuttle is delayed. Demo ETA may change.',
                      // Keep existing notification categories.
                      NotificationCategory.delay,
                    );
                    await controller.loadDriverData();
                  },
                ),
              const AppStatusBadge(label: 'Demo roster • No server connection'),
            ],
          ),
        ),
      );
    });
  }
}
