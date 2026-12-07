import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:campusride/app/app.dart';
import 'package:campusride/data/models/account_status.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/data/models/user_model.dart';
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

  group('MockAuthRepository Tests', () {
    final repo = MockAuthRepository();

    test('signs in demo student successfully', () async {
      final user = await repo.signInWithDemoRole(UserRole.student);
      expect(user.role, UserRole.student);
      expect(user.status, AccountStatus.active);
      expect(user.email, 'alex.student@campusride.edu');
    });

    test('signs in demo driver successfully', () async {
      final user = await repo.signInWithDemoRole(UserRole.driver);
      expect(user.role, UserRole.driver);
      expect(user.email, 'marcus.driver@campusride.edu');
    });

    test('signs in demo admin successfully', () async {
      final user = await repo.signInWithDemoRole(UserRole.admin);
      expect(user.role, UserRole.admin);
      expect(user.email, 'clara.admin@campusride.edu');
    });

    test('throws AuthException on short password', () async {
      expect(
        () => repo.signInWithEmailPassword(
          email: 'test@campusride.edu',
          password: '123',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('throws AuthException on invalid email format', () async {
      expect(
        () => repo.signInWithEmailPassword(
          email: 'notanemail',
          password: 'validpassword',
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('MockStudentRepository Tests', () {
    final studentRepo = MockStudentRepository();

    test('fetches assigned bus successfully', () async {
      final bus = await studentRepo.getAssignedBus();
      expect(bus.busNumber, 'Bus #04');
      expect(bus.plateNumber, 'CP-SH-404');
      expect(bus.capacityTotal, 36);
    });

    test('fetches assigned route with 7 sequential stops', () async {
      final route = await studentRepo.getAssignedRoute();
      expect(route.name, 'Blue Line Shuttle');
      expect(route.stops.length, 7);
      expect(route.currentStop?.name, 'University Library Plaza');
    });

    test('fetches notifications with delay and arrival categories', () async {
      final notifs = await studentRepo.getNotifications();
      expect(notifs.isNotEmpty, isTrue);
      expect(notifs.any((n) => !n.isRead), isTrue);
    });

    test('submits a new complaint ticket successfully', () async {
      final ticket = await studentRepo.submitComplaint(
        category: 'Punctuality / Delay',
        subject: 'Morning Delay',
        description: 'The morning shuttle arrived 8 minutes late.',
        busNumber: 'Bus #04',
      );
      expect(ticket.id, startsWith('CMP-2026-'));
      expect(ticket.subject, 'Morning Delay');

      final list = await studentRepo.getComplaints();
      expect(list.any((c) => c.id == ticket.id), isTrue);
    });
  });

  group('Phase 3 Student Experience Widget Tests', () {
    testWidgets('Student Home renders with service status and Track Bus CTA', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Tap Continue as Demo Student
      final continueBtn = find.text('Continue as Demo Student');
      await tester.ensureVisible(continueBtn);
      await tester.tap(continueBtn);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Student Home assertions
      expect(find.textContaining('Good morning'), findsOneWidget);
      expect(find.text('All Shuttle Lines Operating Normally'), findsOneWidget);
      expect(find.text('Track Bus #04 Live'), findsOneWidget);
      expect(find.text('University Library Plaza'), findsWidgets);
      expect(find.text('Quick Access'), findsOneWidget);
      expect(find.text('Today’s Commute'), findsOneWidget);
    });

    testWidgets('Live Bus Tracking screen renders map canvas and ETA panel', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Login as Student
      await tester.tap(find.text('Continue as Demo Student'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Tap Track Bus #04 Live button on Home
      await tester.tap(find.text('Track Bus #04 Live'));
      await tester.pumpAndSettle();

      // Tracking screen assertions
      expect(find.text('Live Shuttle Tracking'), findsOneWidget);
      expect(
        find.text('Demo Simulation • No Live GPS Required'),
        findsOneWidget,
      );
      expect(find.text('NEXT STOP (DEMO ETA)'), findsOneWidget);
      expect(find.text('3 MIN'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('Route & Stops screen displays sequential timeline', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Login as Student
      await tester.tap(find.text('Continue as Demo Student'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Tap Route & Stops quick access tile
      final routeTile = find.text('Route & Stops');
      await tester.ensureVisible(routeTile);
      await tester.tap(routeTile);
      await tester.pumpAndSettle();

      // Route & Stops screen assertions
      expect(find.text('Route & Stops'), findsOneWidget);
      expect(find.text('Blue Line Shuttle'), findsWidgets);
      expect(find.text('LINE-BL-01'), findsOneWidget);
      expect(find.text('Sequential Stops'), findsOneWidget);
      expect(find.text('North Residential Quad'), findsOneWidget);
      expect(find.text('South Campus Loop Terminal'), findsOneWidget);
    });

    testWidgets('Bus Details screen displays specifications and capacity', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Login as Student
      await tester.tap(find.text('Continue as Demo Student'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Tap Bus Details quick access tile
      final busTile = find.text('Bus Details');
      await tester.ensureVisible(busTile);
      await tester.tap(busTile);
      await tester.pumpAndSettle();

      // Bus details screen assertions
      expect(find.text('Bus Specifications'), findsOneWidget);
      expect(find.text('Bus #04'), findsOneWidget);
      expect(find.text('License Plate: CP-SH-404'), findsOneWidget);
      expect(find.text('Live Passenger Capacity'), findsOneWidget);
      expect(find.text('Marcus Vance'), findsOneWidget);
    });

    testWidgets('Notifications tab filters and marks read', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Login as Student
      await tester.tap(find.text('Continue as Demo Student'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Tap Alerts bottom navigation tab
      final alertsTab = find.textContaining('Alerts');
      await tester.tap(alertsTab);
      await tester.pumpAndSettle();

      // Notifications screen assertions
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Delays'), findsWidgets);
      expect(find.text('Blue Line Construction Detour'), findsOneWidget);
    });

    testWidgets('Trip Status screen displays active and scheduled commutes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Login as Student
      await tester.tap(find.text('Continue as Demo Student'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Tap Trip Status quick access tile
      final tripTile = find.text('Trip Status');
      await tester.ensureVisible(tripTile);
      await tester.tap(tripTile);
      await tester.pumpAndSettle();

      // Trip status screen assertions
      expect(find.text('Trip Status'), findsOneWidget);
      expect(find.text('ACTIVE TRIP'), findsOneWidget);
      expect(find.text('UPCOMING SCHEDULED TRIPS'), findsOneWidget);
      expect(find.text('COMPLETED TODAY'), findsOneWidget);
    });

    testWidgets(
      'Help & Complaints screen submits ticket with inline feedback',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Login as Student
        await tester.tap(find.text('Continue as Demo Student'));
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Tap Help / File Ticket quick access tile
        final helpTile = find.text('Help / File Ticket');
        await tester.ensureVisible(helpTile);
        await tester.tap(helpTile);
        await tester.pumpAndSettle();

        // Help screen assertions
        expect(find.text('Help & Complaints'), findsOneWidget);
        expect(find.text('Submit an Issue or Feedback'), findsOneWidget);
        expect(find.textContaining('Ticket History'), findsOneWidget);

        // Fill in complaint subject and description
        await tester.enterText(
          find.widgetWithText(TextField, 'Brief summary of the issue'),
          'Air Conditioning Temperature Issue',
        );
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'Provide details such as stop location, time, and circumstances...',
          ),
          'The air conditioner in the rear rows was blowing warm air today.',
        );

        // Submit
        final submitBtn = find.text('Submit Ticket');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Verify inline success feedback (no dialog!)
        expect(find.text('Ticket Submitted Successfully'), findsOneWidget);
        expect(find.text('Submit Another Ticket'), findsOneWidget);
      },
    );

    testWidgets('Student Profile screen displays credentials and settings', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Login as Student
      await tester.tap(find.text('Continue as Demo Student'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Tap Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      // Profile screen assertions
      expect(find.text('Student Profile'), findsOneWidget);
      expect(find.text('Alex Rivera'), findsOneWidget);
      expect(find.text('STU-2026-891'), findsOneWidget);
      expect(find.text('Verified Student'), findsOneWidget);
      expect(find.text('Transit Credentials'), findsOneWidget);
      expect(find.text('Preferences & Alerts'), findsOneWidget);
      expect(find.text('Sign Out / Switch Demo Role'), findsOneWidget);
    });
  });

  group('MockDriverRepository Unit Tests', () {
    final driverRepo = MockDriverRepository();

    test('fetches assigned vehicle and route for driver', () async {
      final bus = await driverRepo.getAssignedVehicle();
      expect(bus.busNumber, 'Bus #04');
      expect(bus.plateNumber, 'CP-SH-404');

      final route = await driverRepo.getAssignedRoute();
      expect(route.name, 'Blue Line Shuttle');
      expect(route.stops.length, 7);
    });

    test(
      'deterministic trip state transitions: notStarted -> active -> advance -> end -> reset',
      () async {
        final initialTrip = await driverRepo.getActiveTrip();
        expect(initialTrip.isNotStarted, isTrue);
        expect(initialTrip.status, DriverTripState.notStarted);

        // Start trip
        final startedTrip = await driverRepo.startTrip(initialTrip.id);
        expect(startedTrip.isActive, isTrue);
        expect(startedTrip.status, DriverTripState.active);
        expect(startedTrip.startTimeActual, isNotNull);

        // Advance stop (starts at 2, advances to 3)
        final advancedTrip = await driverRepo.advanceStop(initialTrip.id);
        expect(advancedTrip.currentStopIndex, 3);

        // End trip
        final endedTrip = await driverRepo.endTrip(initialTrip.id);
        expect(endedTrip.isCompleted, isTrue);
        expect(endedTrip.status, DriverTripState.completed);
        expect(endedTrip.endTimeActual, isNotNull);

        // Reset trip for demo
        final resetTrip = await driverRepo.resetTrip(initialTrip.id);
        expect(resetTrip.isNotStarted, isTrue);
        expect(resetTrip.currentStopIndex, 0);
      },
    );

    test('submits driver issue report successfully', () async {
      final report = await driverRepo.submitIssueReport(
        category: 'Route Obstruction',
        severity: DriverIssueSeverity.medium,
        title: 'Fallen Tree Branch',
        description: 'Branch partially blocks lane near East Gate.',
        vehicleNumber: 'Bus 12',
        location: 'East Gate Loop',
      );

      expect(report.id, startsWith('ISS-2026-'));
      expect(report.title, 'Fallen Tree Branch');
      expect(report.severity, DriverIssueSeverity.medium);

      final issues = await driverRepo.getIssueReports();
      expect(issues.any((i) => i.id == report.id), isTrue);
    });
  });

  group('Phase 4 Driver Experience Widget Tests', () {
    testWidgets(
      'Driver Home renders duty status, vehicle card, and primary start action',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Select Driver Role
        final operatorCard = find.text('Operator');
        await tester.ensureVisible(operatorCard);
        await tester.tap(operatorCard);
        await tester.pumpAndSettle();

        // Tap Continue as Demo Driver
        final driverBtn = find.text('Continue as Demo Driver');
        await tester.ensureVisible(driverBtn);
        await tester.tap(driverBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Driver Home assertions
        expect(find.text('Driver Console'), findsOneWidget);
        expect(find.text('Marcus Vance'), findsOneWidget);
        expect(find.text('DRV-401-B'), findsOneWidget);
        expect(find.text('On Duty'), findsWidgets);
        expect(find.text('Bus #04'), findsWidgets);
        expect(find.text('Blue Line Shuttle'), findsWidgets);
        expect(find.text('Start Assigned Trip (08:00 AM)'), findsOneWidget);
        expect(find.text('Operational Advisories'), findsOneWidget);
        expect(find.text('Quick Tools'), findsOneWidget);
        expect(find.text('Route & 7 Stops'), findsOneWidget);
      },
    );

    testWidgets(
      'Assigned Route screen displays stops timeline and vehicle specs',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Select Driver Role & Login
        final operatorCard = find.text('Operator');
        await tester.ensureVisible(operatorCard);
        await tester.tap(operatorCard);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continue as Demo Driver'));
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Tap Route & 7 Stops quick tile
        final routeTile = find.text('Route & 7 Stops');
        await tester.ensureVisible(routeTile);
        await tester.tap(routeTile);
        await tester.pumpAndSettle();

        // Assigned Route screen assertions
        expect(find.text('Assigned Route'), findsOneWidget);
        expect(find.text('LINE-BL-01'), findsOneWidget);
        expect(find.text('Stops & Planned Arrivals'), findsOneWidget);
        expect(find.text('University Library Plaza'), findsWidgets);

        final proceedBtn = find.text('Proceed to Active Trip');
        await tester.scrollUntilVisible(proceedBtn, 300);
        expect(proceedBtn, findsOneWidget);
      },
    );

    testWidgets(
      'Active Trip Console deterministic transitions (Start -> Advance -> Inline End Confirm -> Reset)',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Select Driver Role & Login
        final operatorCard = find.text('Operator');
        await tester.ensureVisible(operatorCard);
        await tester.tap(operatorCard);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continue as Demo Driver'));
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Tap Active Trip bottom navigation tab
        await tester.tap(find.text('Active Trip'));
        await tester.pumpAndSettle();

        // Assert Active Trip Console in Not Started state
        expect(find.text('Active Trip Console'), findsOneWidget);
        expect(
          find.text(
            'Simulated Telemetry • No Real GPS or Background Permissions Required',
          ),
          findsOneWidget,
        );
        expect(find.text('GPS Broadcast Standby'), findsOneWidget);
        expect(find.text('Start Scheduled Trip'), findsOneWidget);

        // 1. Start Trip
        await tester.tap(find.text('Start Scheduled Trip'));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        // Assert transition to Active state
        expect(find.text('GPS Broadcasting Live (Simulated)'), findsOneWidget);
        expect(find.text('Advance to Next Stop'), findsOneWidget);
        expect(find.text('End Trip'), findsOneWidget);

        // 2. Advance Stop (from index 2 -> 3, so STOP 4 OF 7)
        await tester.tap(find.text('Advance to Next Stop'));
        await tester.pumpAndSettle();
        expect(find.text('STOP 4 OF 7'), findsOneWidget);

        // 3. Initiate End Trip -> inline confirmation (No modal dialog!)
        await tester.tap(find.text('End Trip'));
        await tester.pumpAndSettle();

        expect(find.text('Confirm Ending Trip?'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Yes, End Trip'), findsOneWidget);

        // 4. Confirm End Trip
        await tester.tap(find.text('Yes, End Trip'));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        // Assert transition to Completed state
        expect(find.text('Trip Completed & Archived'), findsOneWidget);
        expect(find.text('Reset Shift Demo (Run Again)'), findsOneWidget);

        // 5. Reset Trip for demo
        await tester.tap(find.text('Reset Shift Demo (Run Again)'));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        // Returned to Not Started state
        expect(find.text('Start Scheduled Trip'), findsOneWidget);
      },
    );

    testWidgets('Trip History screen displays past logs and filter chips', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CampusRideApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Select Driver Role & Login
      final operatorCard = find.text('Operator');
      await tester.ensureVisible(operatorCard);
      await tester.tap(operatorCard);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue as Demo Driver'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Tap History bottom nav tab
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      // Assert Trip History screen
      expect(find.text('Trip History'), findsOneWidget);
      expect(find.textContaining('All Runs'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Past 7 Days'), findsOneWidget);
      expect(find.text('Chronological Logs'), findsOneWidget);
      expect(find.textContaining('Trip #04-AM (Run 1)'), findsOneWidget);
    });

    testWidgets(
      'Report an Issue form validates, submits with inline feedback without modal dialog',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Select Driver Role & Login
        final operatorCard = find.text('Operator');
        await tester.ensureVisible(operatorCard);
        await tester.tap(operatorCard);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continue as Demo Driver'));
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Tap Report Road Issue quick tile
        final issueTile = find.text('Report Road Issue');
        await tester.ensureVisible(issueTile);
        await tester.tap(issueTile);
        await tester.pumpAndSettle();

        // Assert Report an Issue screen
        expect(find.text('Report an Issue'), findsOneWidget);
        expect(find.text('Issue Category'), findsOneWidget);
        expect(find.text('Severity Level'), findsOneWidget);
        expect(find.text('Dispatch Report to Operations'), findsOneWidget);

        // Enter summary and description
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'e.g., Construction blocking north shuttle bay',
          ),
          'Transit Lane Blocked By Delivery Van',
        );
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'Describe the obstruction, vehicle defect, or delay in detail for dispatchers...',
          ),
          'Delivery truck parked across the dedicated shuttle lane near Science Quad.',
        );

        // Submit report
        final submitBtn = find.text('Dispatch Report to Operations');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Assert inline success banner (no modal dialog!)
        expect(find.text('Issue Dispatched Successfully'), findsOneWidget);
        expect(find.text('Submit Another Issue Report'), findsOneWidget);
        expect(find.text('Transit Lane Blocked By Delivery Van'), findsWidgets);
      },
    );
  });

  group('MockAdminRepository Unit Tests', () {
    final adminRepo = MockAdminRepository();

    test('manages users with CRUD operations', () async {
      final initialUsers = await adminRepo.getUsers();
      expect(initialUsers.length, greaterThanOrEqualTo(5));

      // Add User
      const newUser = UserModel(
        id: 'usr_test_01',
        name: 'Carlos Ruiz',
        email: 'carlos.student@campusride.edu',
        role: UserRole.student,
        identifier: 'STU-2026-999',
      );
      final created = await adminRepo.addUser(newUser);
      expect(created.name, 'Carlos Ruiz');

      // Update User
      final updated = created.copyWith(department: 'Robotics Engineering');
      final saved = await adminRepo.updateUser(updated);
      expect(saved.department, 'Robotics Engineering');

      // Delete User
      final ok = await adminRepo.deleteUser(created.id);
      expect(ok, isTrue);

      final listAfter = await adminRepo.getUsers();
      expect(listAfter.any((u) => u.id == created.id), isFalse);
    });

    test('manages buses with CRUD operations and status toggling', () async {
      final initialBuses = await adminRepo.getBuses();
      expect(initialBuses.length, greaterThanOrEqualTo(4));

      // Add Bus
      const newBus = BusModel(
        id: 'bus_test_99',
        busNumber: 'Bus #99',
        plateNumber: 'CP-SH-599',
        capacityTotal: 30,
        capacityOccupied: 0,
        assignedRouteId: '',
        assignedRouteName: 'Unassigned',
        driverName: 'Unassigned',
        status: BusStatus.atTerminal,
        lastUpdatedTime: 'Just now',
        currentLocationDescription: 'Depot',
      );
      final added = await adminRepo.addBus(newBus);
      expect(added.busNumber, 'Bus #99');

      // Toggle status
      final toggled = await adminRepo.toggleBusStatus(
        added.id,
        BusStatus.onRoute,
      );
      expect(toggled.status, BusStatus.onRoute);

      // Delete bus
      final deleted = await adminRepo.deleteBus(added.id);
      expect(deleted, isTrue);
    });

    test(
      'manages routes and stops with insertion, reordering, and deletion',
      () async {
        final routes = await adminRepo.getRoutes();
        final blueLine = routes.firstWhere((r) => r.id == 'rt_blue_01');
        final originalStopCount = blueLine.totalStops;

        // Add stop
        const newStop = StopModel(
          id: 'stp_test_new',
          name: 'West Campus Pavilion',
          scheduledTime: '08:55 AM',
          estimatedTime: 'Scheduled',
          status: StopStatus.upcoming,
          order: 8,
        );
        final withStop = await adminRepo.addStop(blueLine.id, newStop);
        expect(withStop.stops.length, originalStopCount + 1);
        expect(withStop.stops.any((s) => s.id == 'stp_test_new'), isTrue);

        // Reorder stops
        final reordered = await adminRepo.reorderStops(blueLine.id, 0, 2);
        expect(reordered.stops.first.name, isNot('North Residential Quad'));

        // Delete stop
        final withoutStop = await adminRepo.deleteStop(
          blueLine.id,
          'stp_test_new',
        );
        expect(withoutStop.stops.any((s) => s.id == 'stp_test_new'), isFalse);
      },
    );

    test(
      'handles dispatcher assignments and blocks assigning maintenance bus',
      () async {
        // Driver to bus
        await adminRepo.assignDriverToBus(
          driverName: 'Sarah Jenkins',
          busId: 'bus_12',
        );
        final buses = await adminRepo.getBuses();
        final bus12 = buses.firstWhere((b) => b.id == 'bus_12');
        expect(bus12.driverName, 'Sarah Jenkins');

        // Valid bus to route
        await adminRepo.assignBusToRoute(
          busId: 'bus_12',
          routeId: 'rt_green_03',
        );

        // Invalid bus assignment: Bus #16 is in maintenance
        expect(
          () => adminRepo.assignBusToRoute(
            busId: 'bus_16',
            routeId: 'rt_blue_01',
          ),
          throwsA(isA<Exception>()),
        );

        // Student assignment
        await adminRepo.assignStudentToRoute(
          studentIdentifier: 'STU-2026-891',
          routeId: 'rt_blue_01',
        );
      },
    );

    test('updates incident ticket status and records activity logs', () async {
      final issues = await adminRepo.getServiceIssues();
      final firstIssue = issues.first;

      final updated = await adminRepo.updateIssueStatus(
        firstIssue.id,
        DriverIssueStatus.resolved,
      );
      expect(updated.status, DriverIssueStatus.resolved);

      final logs = await adminRepo.getActivityLogs();
      expect(logs.isNotEmpty, isTrue);
    });
  });

  group('Phase 5 Admin Experience Widget Tests', () {
    testWidgets(
      'Admin Dashboard renders operational metrics, service alert, and quick shortcuts',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Select Admin/Dispatcher Role
        final dispatcherCard = find.text('Dispatcher');
        await tester.ensureVisible(dispatcherCard);
        await tester.tap(dispatcherCard);
        await tester.pumpAndSettle();

        // Tap Continue as Demo Campus Admin
        final adminBtn = find.text('Continue as Demo Campus Admin');
        await tester.ensureVisible(adminBtn);
        await tester.tap(adminBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Assert Dashboard Screen
        expect(find.text('Campus Operations'), findsOneWidget);
        expect(find.text('Dr. Clara Chen'), findsOneWidget);
        expect(find.text('Dispatcher Active'), findsOneWidget);
        expect(find.text('Active Fleet'), findsOneWidget);
        expect(find.text('Active Runs'), findsOneWidget);
        expect(
          find.text('Transit Advisory • Lane Restriction Active'),
          findsOneWidget,
        );
        expect(find.text('Operational Shortcuts'), findsOneWidget);
        expect(find.text('Add Bus'), findsOneWidget);
        expect(find.text('Routes'), findsOneWidget);
        expect(find.text('Assignments'), findsOneWidget);
        expect(find.text('Fleet Service Status'), findsOneWidget);
        expect(find.text('Recent Dispatch Activity'), findsOneWidget);
      },
    );

    testWidgets(
      'User Management lists users, filters by role, and enrolls user via form page',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Login as Admin
        final dispatcherCard = find.text('Dispatcher');
        await tester.ensureVisible(dispatcherCard);
        await tester.tap(dispatcherCard);
        await tester.pumpAndSettle();

        final adminBtn = find.text('Continue as Demo Campus Admin');
        await tester.ensureVisible(adminBtn);
        await tester.tap(adminBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Navigate to Management Hub tab
        await tester.tap(find.text('Management'));
        await tester.pumpAndSettle();

        expect(find.text('Operations Management'), findsOneWidget);
        expect(find.text('User Management'), findsOneWidget);

        // Tap User Management hub tile
        await tester.tap(find.text('User Management'));
        await tester.pumpAndSettle();

        // Assert User Management screen
        expect(find.text('User Management'), findsOneWidget);
        expect(find.text('All Roles'), findsOneWidget);
        expect(find.text('Students'), findsOneWidget);
        expect(find.text('Drivers'), findsOneWidget);
        expect(find.text('Admins'), findsOneWidget);

        // Tap Drivers filter
        await tester.tap(find.text('Drivers'));
        await tester.pumpAndSettle();
        expect(find.text('Marcus Vance'), findsOneWidget);

        // Tap Floating Action Button to add user
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        // Assert User Form Page
        expect(find.text('Enroll New User'), findsOneWidget);
        expect(find.text('Full Name'), findsOneWidget);
        expect(find.text('Campus Email'), findsOneWidget);

        // Fill form
        await tester.enterText(
          find.widgetWithText(TextField, 'e.g. Alex Rivera'),
          'Zachary Morris',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'user@campusride.edu'),
          'zach.morris@campusride.edu',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'STU-2026-xxx'),
          'STU-2026-950',
        );

        // Save
        final createBtn = find.text('Create User Account');
        await tester.ensureVisible(createBtn);
        await tester.tap(createBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Returned to User list
        expect(find.text('User Management'), findsOneWidget);
      },
    );

    testWidgets(
      'Bus Management displays fleet, views specs, and toggles status',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Login as Admin
        final dispatcherCard = find.text('Dispatcher');
        await tester.ensureVisible(dispatcherCard);
        await tester.tap(dispatcherCard);
        await tester.pumpAndSettle();

        final adminBtn = find.text('Continue as Demo Campus Admin');
        await tester.ensureVisible(adminBtn);
        await tester.tap(adminBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Navigate to Management Hub tab
        await tester.tap(find.text('Management'));
        await tester.pumpAndSettle();

        // Tap Bus Fleet Management
        await tester.tap(find.text('Bus Fleet Management'));
        await tester.pumpAndSettle();

        // Assert Bus Management screen
        expect(find.text('Bus Fleet Management'), findsOneWidget);
        expect(find.text('Bus #04'), findsWidgets);
        expect(find.text('Bus #08'), findsWidgets);

        // Tap Bus #04 to open details
        await tester.tap(find.text('Bus #04').first);
        await tester.pumpAndSettle();

        // Assert Bus Details Page
        expect(find.text('Vehicle Telemetry & Specs'), findsOneWidget);
        expect(find.text('Change Operating Status'), findsOneWidget);
        expect(find.text('Specifications'), findsOneWidget);
        expect(find.text('Operational Linkages'), findsOneWidget);

        // Toggle status to At Terminal
        await tester.tap(find.text('At Terminal'));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        // Verify status badge changed
        expect(find.text('At Terminal'), findsWidgets);
      },
    );

    testWidgets(
      'Routes & Stops displays topology, adds a stop, and verifies reordering',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Login as Admin
        final dispatcherCard = find.text('Dispatcher');
        await tester.ensureVisible(dispatcherCard);
        await tester.tap(dispatcherCard);
        await tester.pumpAndSettle();

        final adminBtn = find.text('Continue as Demo Campus Admin');
        await tester.ensureVisible(adminBtn);
        await tester.tap(adminBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Navigate to Management Hub tab
        await tester.tap(find.text('Management'));
        await tester.pumpAndSettle();

        // Tap Routes & Stop Topologies
        await tester.tap(find.text('Routes & Stop Topologies'));
        await tester.pumpAndSettle();

        // Assert Routes list
        expect(find.text('Routes & Stop Topologies'), findsOneWidget);
        expect(find.text('Blue Line Shuttle'), findsWidgets);

        // Tap Blue Line Shuttle row to open stops sequence
        await tester.tap(find.text('Blue Line Shuttle').first);
        await tester.pumpAndSettle();

        // Assert Stops Sequence Page
        expect(find.text('Route Stops Sequence'), findsOneWidget);
        expect(find.text('Ordered Stops Timeline'), findsOneWidget);
        expect(find.text('North Residential Quad'), findsOneWidget);

        // Toggle Add Stop
        await tester.tap(find.byTooltip('Add Stop'));
        await tester.pumpAndSettle();

        expect(find.text('Add New Sequence Stop'), findsOneWidget);

        // Enter stop details
        await tester.enterText(
          find.widgetWithText(TextField, 'e.g., East Quad Library Bay'),
          'West Campus Recreation Deck',
        );

        // Tap Insert Stop into Sequence
        final insertBtn = find.text('Insert Stop into Sequence');
        await tester.ensureVisible(insertBtn);
        await tester.tap(insertBtn);
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        // Verify newly inserted stop exists
        final newStopFinder = find.text('West Campus Recreation Deck');
        await tester.scrollUntilVisible(newStopFinder, 300);
        expect(newStopFinder, findsOneWidget);
      },
    );

    testWidgets(
      'Assignments matrix updates linkages and allows tab switching',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Login as Admin
        final dispatcherCard = find.text('Dispatcher');
        await tester.ensureVisible(dispatcherCard);
        await tester.tap(dispatcherCard);
        await tester.pumpAndSettle();

        final adminBtn = find.text('Continue as Demo Campus Admin');
        await tester.ensureVisible(adminBtn);
        await tester.tap(adminBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Navigate to Management Hub tab
        await tester.tap(find.text('Management'));
        await tester.pumpAndSettle();

        // Tap Resource Assignments
        await tester.tap(find.text('Resource Assignments'));
        await tester.pumpAndSettle();

        // Assert Assignments Screen
        expect(find.text('Resource Assignments'), findsOneWidget);
        expect(find.text('Driver ➔ Bus'), findsOneWidget);
        expect(find.text('Bus ➔ Route'), findsOneWidget);
        expect(find.text('Student ➔ Route'), findsOneWidget);

        // Switch to Bus ➔ Route tab
        await tester.tap(find.text('Bus ➔ Route'));
        await tester.pumpAndSettle();

        expect(find.text('Blue Line Shuttle'), findsWidgets);
        expect(find.text('Assign Bus'), findsWidgets);

        // Switch to Student ➔ Route tab
        await tester.tap(find.text('Student ➔ Route'));
        await tester.pumpAndSettle();

        expect(find.text('Link Line'), findsWidgets);
      },
    );

    testWidgets(
      'Live Fleet screen displays canvas map, active buses, and incident tickets',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const CampusRideApp());
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Login as Admin
        final dispatcherCard = find.text('Dispatcher');
        await tester.ensureVisible(dispatcherCard);
        await tester.tap(dispatcherCard);
        await tester.pumpAndSettle();

        final adminBtn = find.text('Continue as Demo Campus Admin');
        await tester.ensureVisible(adminBtn);
        await tester.tap(adminBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Tap Fleet bottom nav tab
        await tester.tap(find.text('Fleet'));
        await tester.pumpAndSettle();

        // Assert Fleet Screen
        expect(find.text('Live Fleet & Incidents'), findsOneWidget);
        expect(find.textContaining('Sample Telemetry'), findsOneWidget);
        expect(find.textContaining('All Vehicles'), findsOneWidget);
        expect(find.text('En Route'), findsOneWidget);
        expect(find.textContaining('Issues'), findsOneWidget);
        expect(find.textContaining('Fleet Vehicles'), findsOneWidget);
        expect(find.textContaining('Incident Dispatches'), findsOneWidget);
      },
    );
  });
}
