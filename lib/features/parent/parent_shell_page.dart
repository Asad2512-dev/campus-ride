import 'package:campusride/data/models/user_role.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/core/theme/app_text_styles.dart';
import 'package:campusride/core/widgets/app_bottom_navigation.dart';
import 'package:campusride/core/widgets/app_button.dart';
import 'package:campusride/core/widgets/app_empty_state.dart';
import 'package:campusride/core/widgets/app_status_badge.dart';
import 'package:campusride/core/widgets/campus_map_canvas.dart';
import 'package:campusride/data/models/parent_student.dart';
import 'package:campusride/features/parent/parent_controller.dart';
import 'package:campusride/features/parent/parent_support_page.dart';

String parentTime(DateTime at) => at.toLocal().toString().split('.').first;

class ParentShellPage extends GetView<ParentController> {
  const ParentShellPage({super.key});
  static const titles = [
    'Family Dashboard',
    'Track Shuttle',
    'Attendance History',
    'Safety Notifications',
    'Parent Profile',
  ];

  @override
  Widget build(BuildContext context) => Obx(() {
    final index = controller.tab.value;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(titles[index]),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: controller.refreshData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          // Subscribe to shared attendance, notification and complaint mutations.
          controller.store.revision.value;
          if (controller.auth.currentUser.value?.role != UserRole.parent) {
            return const SizedBox.shrink();
          }
          if (controller.loading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.error.value.isNotEmpty) {
            return AppEmptyState(
              title: controller.error.value,
              actionLabel: 'Retry',
              onAction: controller.refreshData,
            );
          }
          if (controller.selected == null) {
            return AppEmptyState(
              title: 'No linked children',
              message: 'Contact campus transport to link your child.',
              actionLabel: 'Return to role selection',
              onAction: controller.auth.signOut,
            );
          }
          return RefreshIndicator(
            onRefresh: controller.refreshData,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _childSelector(),
                const SizedBox(height: 16),
                ...switch (index) {
                  0 => _home(),
                  1 => _track(),
                  2 => _attendance(context),
                  3 => _alerts(),
                  _ => _profile(),
                },
                const SizedBox(height: 24),
              ],
            ),
          );
        }),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: index,
        onTap: (i) => controller.tab.value = i,
        items: const [
          AppBottomNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Home',
          ),
          AppBottomNavItem(
            icon: Icons.map_outlined,
            activeIcon: Icons.map_rounded,
            label: 'Track',
          ),
          AppBottomNavItem(
            icon: Icons.fact_check_outlined,
            label: 'Attendance',
          ),
          AppBottomNavItem(icon: Icons.notifications_outlined, label: 'Alerts'),
          AppBottomNavItem(
            icon: Icons.person_outline_rounded,
            label: 'Profile',
          ),
        ],
      ),
    );
  });

  Widget _childSelector() => DropdownButtonFormField<String>(
    key: ValueKey(controller.selectedId.value),
    initialValue: controller.selectedId.value,
    isExpanded: true,
    decoration: const InputDecoration(
      labelText: 'Linked child',
      prefixIcon: Icon(Icons.family_restroom_rounded),
    ),
    items: controller.children
        .map(
          (c) => DropdownMenuItem(
            value: c.studentId,
            child: Text(c.student.name, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList(),
    onChanged: (id) {
      if (id != null) controller.select(id);
    },
  );

  Widget _card(String title, List<Widget> children, {IconData? icon}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.primaryGreen),
                  const SizedBox(width: 8),
                ],
                Expanded(child: Text(title, style: AppTextStyles.titleSmall)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      );

  Widget _line(IconData icon, String title, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGreen),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.labelSmall),
              Text(value, style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _status() {
    final status = controller.status;
    return AppStatusBadge(
      label: status.label,
      icon: switch (status) {
        JourneyStatus.droppedOff => Icons.verified_user_outlined,
        JourneyStatus.absent => Icons.person_off_outlined,
        JourneyStatus.delayed => Icons.schedule_rounded,
        _ => Icons.directions_bus_rounded,
      },
      type: status == JourneyStatus.absent || status == JourneyStatus.delayed
          ? StatusType.warning
          : StatusType.success,
    );
  }

  List<Widget> _home() {
    final child = controller.selected!;
    final alerts = controller.store.alerts(
      controller.auth.currentUser.value,
      child.studentId,
    );
    return [
      Text(
        'Hello, ${controller.auth.currentUser.value!.name.split(' ').first}',
        style: AppTextStyles.headingSmall,
      ),
      const SizedBox(height: 4),
      Text(
        'A little peace of mind, every journey.',
        style: AppTextStyles.bodyMedium,
      ),
      const SizedBox(height: 18),
      _card(child.student.name, [
        Row(
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: AppColors.softMint,
              child: Text(
                child.student.initials,
                style: AppTextStyles.titleSmall,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${child.student.identifier}\n${child.student.department}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _status(),
        const SizedBox(height: 8),
        Text(
          'Latest update: ${alerts.isEmpty ? 'No new trip updates' : alerts.first.title}',
        ),
      ], icon: Icons.shield_outlined),
      _transport(),
      _card('Quick actions', [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              label: const Text('Track shuttle'),
              avatar: const Icon(Icons.map_outlined),
              onPressed: () => controller.tab.value = 1,
            ),
            ActionChip(
              label: const Text('Attendance'),
              avatar: const Icon(Icons.fact_check_outlined),
              onPressed: () => controller.tab.value = 2,
            ),
            ActionChip(
              label: const Text('Support'),
              avatar: const Icon(Icons.support_agent),
              onPressed: _support,
            ),
          ],
        ),
      ]),
      _card('Recent safety updates', [
        if (alerts.isEmpty)
          const Text(
            'All quiet. Driver trip and attendance updates will appear here.',
          ),
        ...alerts
            .take(3)
            .map((n) => _line(n.category.icon, n.title, n.timestamp)),
        TextButton(
          onPressed: () => controller.tab.value = 3,
          child: const Text('View all alerts'),
        ),
      ]),
      const Text(
        'Demonstration data • GPS, profiles and transport records are simulated.',
      ),
    ];
  }

  Widget _transport() => _card('Assigned transport', [
    _line(
      Icons.directions_bus_outlined,
      controller.bus.value!.busNumber,
      controller.bus.value!.plateNumber,
    ),
    _line(Icons.alt_route, 'Route', controller.route.value!.name),
    _line(Icons.trip_origin, 'Pickup', controller.selected!.pickup),
    _line(Icons.location_on_outlined, 'Drop-off', controller.selected!.dropoff),
    _line(
      Icons.person_outline,
      'Driver',
      '${controller.bus.value!.driverName}\n+1 (555) 345-6789',
    ),
    _line(
      Icons.schedule,
      'Estimated arrival',
      controller.eta == null
          ? 'Unavailable • no active trip or reliable signal'
          : '${controller.eta} min • simulated route estimate',
    ),
  ], icon: Icons.directions_bus_rounded);

  List<Widget> _track() {
    final trip = controller.trip.value!;
    final stops = controller.route.value!.stops;
    if (stops.isEmpty) {
      return [
        const AppEmptyState(
          title: 'No route stops available',
          message: 'Campus dispatch has not configured stops for this route.',
        ),
      ];
    }
    final current = trip.currentStopIndex.clamp(0, stops.length - 1);
    final noSignal = controller.signal.value == 'Offline';
    final stale = controller.signal.value == 'Stale GPS';
    return [
      const AppStatusBadge(
        label: 'Demo Simulation • No live GPS',
        icon: Icons.sensors,
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        initialValue: controller.signal.value,
        decoration: const InputDecoration(
          labelText: 'Demonstration signal state',
        ),
        items: [
          'Simulation',
          'Stale GPS',
          'Offline',
        ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
        onChanged: (s) => controller.signal.value = s!,
      ),
      const SizedBox(height: 12),
      if (noSignal || stale)
        _card(
          noSignal ? 'Location unavailable' : 'Location is stale',
          [
            Text(
              noSignal
                  ? 'No signal. Arrival estimates are hidden.'
                  : 'Last simulated signal is over 8 minutes old. Arrival estimates are hidden.',
            ),
            TextButton(
              onPressed: () {
                controller.signal.value = 'Simulation';
                controller.refreshData();
              },
              child: const Text('Reconnect and refresh'),
            ),
          ],
          icon: Icons.wifi_off,
        ),
      if (!noSignal)
        SizedBox(
          height: 260,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: InteractiveViewer(
              key: ValueKey(controller.recenter.value),
              minScale: 1,
              maxScale: 3,
              child: CampusMapCanvas(
                progress: trip.progressRatio,
                stopNames: stops.map((s) => s.name).toList(),
              ),
            ),
          ),
        ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: () => controller.recenter.value++,
            icon: const Icon(Icons.my_location),
            label: const Text('Recenter'),
          ),
          TextButton.icon(
            onPressed: controller.refreshData,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh location'),
          ),
        ],
      ),
      _card('Route progression', [
        LinearProgressIndicator(value: trip.progressRatio),
        _line(Icons.navigation_outlined, 'Current stop', stops[current].name),
        _line(
          Icons.next_plan_outlined,
          'Next stop',
          current + 1 < stops.length ? stops[current + 1].name : 'Final stop',
        ),
        Text(
          'Updated: ${noSignal
              ? 'Signal lost'
              : stale
              ? '8 minutes ago (demo)'
              : parentTime(controller.updated.value!)}',
        ),
        const SizedBox(height: 12),
        ...stops.asMap().entries.map(
          (s) => _line(
            s.key < current
                ? Icons.check_circle_outline
                : Icons.location_on_outlined,
            'Stop ${s.key + 1}',
            s.value.name,
          ),
        ),
      ]),
      _transport(),
    ];
  }

  List<Widget> _attendance(BuildContext context) {
    final all = controller.store.events(
      controller.auth.currentUser.value,
      controller.selectedId.value,
    );
    final date = controller.date.value;
    final filtered = all
        .where(
          (e) =>
              date == null ||
              (e.at.year == date.year &&
                  e.at.month == date.month &&
                  e.at.day == date.day),
        )
        .toList();
    final now = DateTime.now();
    final today = all
        .where(
          (e) =>
              e.at.year == now.year &&
              e.at.month == now.month &&
              e.at.day == now.day,
        )
        .toList();
    String timeFor(JourneyStatus status) {
      final matches = today.where((e) => e.status == status);
      return matches.isEmpty ? 'Not recorded' : parentTime(matches.last.at);
    }

    return [
      _card("Today's journey", [
        _status(),
        _line(Icons.login, 'Pickup', timeFor(JourneyStatus.pickedUp)),
        _line(Icons.logout, 'Drop-off', timeFor(JourneyStatus.droppedOff)),
        _line(
          Icons.person_off_outlined,
          'Absence',
          timeFor(JourneyStatus.absent),
        ),
        const Text(
          'Read-only • Attendance is recorded by the assigned driver.',
        ),
      ]),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            icon: const Icon(Icons.date_range),
            label: Text(
              date == null
                  ? 'Filter by date'
                  : parentTime(date).split(' ').first,
            ),
            onPressed: () async {
              final chosen = await showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: now,
                initialDate: date ?? now,
              );
              if (chosen != null) controller.date.value = chosen;
            },
          ),
          if (date != null)
            TextButton(
              onPressed: () => controller.date.value = null,
              child: const Text('All dates'),
            ),
        ],
      ),
      _card('Journey timeline & previous trips', [
        if (filtered.isEmpty)
          const Text(
            'No attendance records for this period. Start a trip and record attendance in Driver.',
          ),
        ...filtered.reversed.map(
          (e) => _line(
            e.status == JourneyStatus.absent
                ? Icons.person_off
                : Icons.check_circle_outline,
            '${e.status.label} • ${e.direction}',
            '${parentTime(e.at)}\nTrip: ${e.tripId}',
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Only recorded journeys appear here. The current demo assignment supports morning runs.',
        ),
      ]),
    ];
  }

  List<Widget> _alerts() {
    final alerts = controller.store.alerts(
      controller.auth.currentUser.value,
      controller.selectedId.value,
    );
    return [
      _card('Travel & safety alerts', [
        Text('${alerts.where((n) => !n.isRead).length} unread'),
        TextButton(
          onPressed: alerts.isEmpty
              ? null
              : () => controller.store.markRead(
                  controller.auth.currentUser.value,
                  controller.selectedId.value,
                ),
          child: const Text('Mark all as read'),
        ),
      ]),
      if (alerts.isEmpty)
        const AppEmptyState(
          title: 'No safety notifications',
          message:
              'Trip, pickup, drop-off and dispatch updates will appear here.',
        ),
      ...alerts.map(
        (n) => _card(n.title, [
          Text(n.message),
          const SizedBox(height: 8),
          Text(n.timestamp),
          if (!n.isRead)
            TextButton.icon(
              icon: const Icon(Icons.circle, size: 8),
              label: const Text('Unread • Mark as read'),
              onPressed: () => controller.store.markRead(
                controller.auth.currentUser.value,
                controller.selectedId.value,
                notificationId: n.id,
              ),
            )
          else
            const Text('Read'),
        ], icon: n.category.icon),
      ),
    ];
  }

  List<Widget> _profile() {
    final user = controller.auth.currentUser.value!;
    return [
      _card(user.name, [
        _line(Icons.email_outlined, 'Email', user.email),
        _line(Icons.phone_outlined, 'Contact', user.phone),
        _line(
          Icons.badge_outlined,
          'Account',
          '${user.identifier} • Active demo guardian',
        ),
      ], icon: Icons.person_outline),
      _card('Linked children', [
        ...controller.children.map(
          (c) => _line(
            Icons.school_outlined,
            c.student.name,
            '${c.student.identifier} • ${c.relationship}',
          ),
        ),
      ]),
      _card('Notification preferences', [
        ...[
          'Trip updates',
          'Safety alerts',
          'Administrative announcements',
        ].map((key) {
          final pref = '${user.id}:$key';
          return SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(key),
            value: controller.store.preferences[pref] ?? true,
            onChanged: (v) {
              controller.store.preferences[pref] = v;
              controller.store.revision.value++;
            },
          );
        }),
        const Text(
          'Demo preferences are saved for this app session. In-app safety history remains available; no push or SMS is sent.',
        ),
      ]),
      AppButton(
        label: 'Help & support',
        icon: Icons.support_agent,
        onPressed: _support,
      ),
      const SizedBox(height: 12),
      AppButton(
        label: 'Logout • Return to demo roles',
        variant: AppButtonVariant.outlined,
        onPressed: controller.auth.signOut,
      ),
    ];
  }

  void _support() => Get.to(() => const ParentSupportPage());
}
