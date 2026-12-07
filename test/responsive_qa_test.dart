import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:campusride/app/app.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/data/repositories/mock_admin_repository.dart';
import 'package:campusride/data/repositories/mock_auth_repository.dart';
import 'package:campusride/data/repositories/mock_driver_repository.dart';
import 'package:campusride/data/repositories/mock_student_repository.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('Phase 6 Multi-Viewport Responsiveness Tests', () {
    final viewports = <double, String>{
      320: 'Small Phone (320px)',
      360: 'Compact Android (360px)',
      375: 'Standard Phone (375px)',
      390: 'Modern Android (390px)',
      414: 'Large Phone (414px)',
      768: 'Tablet (768px)',
      1024: 'Large Tablet (1024px)',
    };

    for (final entry in viewports.entries) {
      final width = entry.key;
      final label = entry.value;

      testWidgets('Renders Welcome Screen cleanly on $label without overflow', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width * 2.0, 800 * 2.0);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        expect(find.text('Campus Transit'), findsOneWidget);
        expect(find.text('Passenger'), findsOneWidget);
        expect(find.text('Operator'), findsOneWidget);
        expect(find.text('Dispatcher'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'Renders Student Experience on $label without flex overflows',
        (tester) async {
          tester.view.physicalSize = Size(width * 2.0, 900 * 2.0);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(const CampusRideApp());
          await tester.pump(const Duration(seconds: 3));
          await tester.pumpAndSettle();

          // Enter as Student
          final studentBtn = find.text('Continue as Demo Student');
          await tester.ensureVisible(studentBtn);
          await tester.tap(studentBtn);
          await tester.pump(const Duration(seconds: 2));
          await tester.pumpAndSettle();

          expect(find.textContaining('Alex'), findsWidgets);
          expect(find.text('Track Bus #04 Live'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('Renders Driver Console on $label without flex overflows', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width * 2.0, 900 * 2.0);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Select Driver
        final opCard = find.text('Operator');
        await tester.ensureVisible(opCard);
        await tester.tap(opCard);
        await tester.pumpAndSettle();

        final driverBtn = find.text('Continue as Demo Driver');
        await tester.ensureVisible(driverBtn);
        await tester.tap(driverBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(find.text('Driver Console'), findsOneWidget);
        expect(find.text('Marcus Vance'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Renders Admin Dashboard on $label without flex overflows', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width * 2.0, 900 * 2.0);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Select Admin
        final dispCard = find.text('Dispatcher');
        await tester.ensureVisible(dispCard);
        await tester.tap(dispCard);
        await tester.pumpAndSettle();

        final adminBtn = find.text('Continue as Demo Campus Admin');
        await tester.ensureVisible(adminBtn);
        await tester.tap(adminBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(find.text('Campus Operations'), findsOneWidget);
        expect(find.text('Active Fleet'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Phase 6 QA State & Mock Integrity Tests', () {
    test('MockAuthRepository signs in and isolates demo roles', () async {
      final repo = MockAuthRepository();

      final student = await repo.signInWithDemoRole(UserRole.student);
      expect(student.role, UserRole.student);
      expect(student.name, 'Alex Rivera');

      final driver = await repo.signInWithDemoRole(UserRole.driver);
      expect(driver.role, UserRole.driver);
      expect(driver.name, 'Marcus Vance');

      final admin = await repo.signInWithDemoRole(UserRole.admin);
      expect(admin.role, UserRole.admin);
      expect(admin.name, 'Dr. Clara Chen');
    });

    test(
      'MockStudentRepository provides deterministic bus, route, and notifications',
      () async {
        final repo = MockStudentRepository();

        final bus = await repo.getAssignedBus();
        expect(bus.busNumber, isNotEmpty);

        final route = await repo.getAssignedRoute();
        expect(route.stops, isNotEmpty);
        expect(route.stops.first.isCompleted, isTrue);

        final notifications = await repo.getNotifications();
        expect(notifications.length, greaterThanOrEqualTo(4));
      },
    );

    test(
      'MockDriverRepository handles trip transitions deterministically',
      () async {
        final repo = MockDriverRepository();

        final trip = await repo.getActiveTrip();
        expect(trip.status, DriverTripState.notStarted);

        final started = await repo.startTrip(trip.id);
        expect(started.status, DriverTripState.active);

        final completed = await repo.endTrip(trip.id);
        expect(completed.status, DriverTripState.completed);
      },
    );

    test(
      'MockAdminRepository enforces maintenance bus assignment rules',
      () async {
        final repo = MockAdminRepository();

        // Bus 16 is in maintenance
        expect(
          repo.assignBusToRoute(busId: 'bus_16', routeId: 'rt_blue_01'),
          throwsA(isA<Exception>()),
        );
      },
    );
  });
}
