import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:campusride/app/app.dart';
import 'package:campusride/app/routes/app_pages.dart';
import 'package:campusride/data/models/complaint_model.dart';
import 'package:campusride/data/models/parent_student.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/data/repositories/demo_transport_store.dart';
import 'package:campusride/data/repositories/mock_auth_repository.dart';
import 'package:campusride/features/auth/auth_controller.dart';
import 'package:campusride/features/parent/parent_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const parent = MockAuthRepository.parentDemo;
  const driver = MockAuthRepository.driverDemo;
  const admin = MockAuthRepository.adminDemo;
  const student = MockAuthRepository.studentDemo;

  test(
    'linked child isolation, driver transitions, alerts and admin responses',
    () async {
      final store = DemoTransportStore();
      expect(store.children(parent).length, 2);
      expect(() => store.child(parent, 'unrelated'), throwsStateError);
      expect(() => store.children(student), throwsStateError);
      expect(
        () => store.children(parent.copyWith(id: 'other')),
        returnsNormally,
      );
      expect(store.children(parent.copyWith(id: 'other')), isEmpty);
      await expectLater(
        store.record(parent, student.id, JourneyStatus.pickedUp),
        throwsStateError,
      );
      await expectLater(
        store.record(driver, student.id, JourneyStatus.pickedUp),
        throwsStateError,
      );
      final scheduled = await store.driver.getActiveTrip();
      await store.driver.startTrip(scheduled.id);
      await store.record(driver, student.id, JourneyStatus.pickedUp);
      final trip = await store.driver.getActiveTrip();
      expect(store.status(parent, student.id, trip), JourneyStatus.pickedUp);
      expect(store.events(parent, store.links[1].studentId), isEmpty);
      await expectLater(
        store.record(driver, student.id, JourneyStatus.pickedUp),
        throwsStateError,
      );
      await store.record(driver, student.id, JourneyStatus.droppedOff);
      expect(store.status(parent, student.id, trip), JourneyStatus.droppedOff);
      expect(store.alerts(parent, student.id).length, 2);
      expect(store.studentAlerts(student).length, 2);
      store.markRead(parent, student.id);
      expect(store.studentAlerts(student).every((n) => !n.isRead), isTrue);
      expect(store.alerts(parent, student.id).every((n) => n.isRead), isTrue);
      await store.record(
        driver,
        store.links[1].studentId,
        JourneyStatus.absent,
      );
      expect(
        store.status(parent, store.links[1].studentId, trip),
        JourneyStatus.absent,
      );
      await expectLater(
        store.record(
          driver,
          store.links[1].studentId,
          JourneyStatus.droppedOff,
        ),
        throwsStateError,
      );
      store.submit(
        parent,
        student.id,
        'Safety',
        'Please review the pickup stop lighting.',
      );
      expect(() => store.adminComplaints(parent), throwsStateError);
      final ticket = store.adminComplaints(admin).single;
      store.respond(
        admin,
        ticket.id,
        ComplaintStatus.inReview,
        'Dispatch is reviewing.',
      );
      expect(
        store.complaints(parent).single.responseNote,
        'Dispatch is reviewing.',
      );
      expect(
        () =>
            store.respond(parent, ticket.id, ComplaintStatus.resolved, 'Done'),
        throwsStateError,
      );
      await store.driver.endTrip(trip.id);
      await store.driver.resetTrip(trip.id);
      final reset = await store.driver.getActiveTrip();
      expect(reset.id, isNot(trip.id));
      expect(reset.startTimeActual, isNull);
      expect(
        store.events(parent, student.id).length,
        2,
      ); // History survives a new run.
      expect(store.status(parent, student.id, reset), JourneyStatus.waiting);
    },
  );

  setUp(() {
    Get.testMode = true;
    Get.reset();
  });
  tearDown(() {
    Get.reset();
  });

  for (final width in [320.0, 390.0, 768.0]) {
    testWidgets('Parent tabs, child selection and support at $width px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Parent'));
      await tester.tap(find.text('Parent'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continue as Demo Parent'));
      await tester.tap(find.text('Continue as Demo Parent'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Family Dashboard'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final c = Get.find<ParentController>();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Maya Rivera').last);
      await tester.pumpAndSettle();
      expect(c.selected!.student.name, 'Maya Rivera');
      for (final label in ['Track', 'Attendance', 'Alerts', 'Profile']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      c.tab.value = 1;
      c.signal.value = 'Offline';
      await tester.pumpAndSettle();
      expect(find.text('Location unavailable'), findsOneWidget);
      c.signal.value = 'Stale GPS';
      await tester.pumpAndSettle();
      expect(find.text('Location is stale'), findsOneWidget);
      c.tab.value = 4;
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Help & support'), 300);
      await tester.tap(find.text('Help & support'));
      await tester.pumpAndSettle();
      expect(find.text('Complaints & Support'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField),
        'Please review our shuttle pickup time.',
      );
      await tester.ensureVisible(find.text('Submit complaint'));
      await tester.tap(find.text('Submit complaint'));
      await tester.pumpAndSettle();
      expect(
        find.text('Complaint submitted to campus dispatch.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      // Route guards reject Parent attempts to open Driver and Admin screens.
      expect(RoleGuard(UserRole.driver).redirect('/driver')?.name, '/welcome');
      expect(RoleGuard(UserRole.admin).redirect('/admin')?.name, '/welcome');
      expect(
        Get.find<AuthController>().currentUser.value?.role,
        UserRole.parent,
      );
      Get.back<void>();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Sign Out'),
        300,
      );
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm-sign-out')));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Select Demo Role'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
