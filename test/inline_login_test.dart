import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:campusride/app/app.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/data/repositories/mock_auth_repository.dart';
import 'package:campusride/features/auth/login_controller.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });
  tearDown(() => Get.reset());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CampusRideApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Welcome shows empty fields and validates without leaving the page',
    (tester) async {
      await open(tester);
      expect(Get.currentRoute, AppRoutes.welcome);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In with Email'), findsNothing);
      expect(Get.find<LoginController>().emailController.text, isEmpty);
      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('University email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(Get.currentRoute, AppRoutes.welcome);
    },
  );

  for (final entry in {
    MockAuthRepository.studentDemo.email: AppRoutes.studentHome,
    MockAuthRepository.parentDemo.email: AppRoutes.parentHome,
    MockAuthRepository.driverDemo.email: AppRoutes.driverHome,
    MockAuthRepository.adminDemo.email: AppRoutes.adminHome,
  }.entries) {
    testWidgets('Inline sign-in routes ${entry.key} to the correct dashboard', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(find.byType(TextFormField).at(0), entry.key);
      await tester.enterText(find.byType(TextFormField).at(1), 'campus2026');
      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(Get.currentRoute, entry.value);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Recovery returns to inline fields with email preserved', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(
      find.byType(TextFormField).first,
      'alex.student@campusride.edu',
    );
    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.forgotPassword);
    Get.back<void>();
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.welcome);
    expect(
      Get.find<LoginController>().emailController.text,
      'alex.student@campusride.edu',
    );
  });

  testWidgets('Inline fields support small screen and keyboard resizing', (
    tester,
  ) async {
    await open(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).last);
    await tester.enterText(find.byType(TextFormField).last, 'password123');
    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isTrue,
    );
    await tester.ensureVisible(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });
}
