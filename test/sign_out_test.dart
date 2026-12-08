import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/core/widgets/sign_out_dialog.dart';
import 'package:campusride/data/repositories/mock_auth_repository.dart';
import 'package:campusride/features/auth/auth_controller.dart';

class _AuthRepository extends MockAuthRepository {
  int signOutCalls = 0;
  bool fail = false;

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (fail) throw StateError('Connection lost');
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });
  tearDown(() => Get.reset());

  Future<AuthController> mount(
    WidgetTester tester,
    _AuthRepository repository,
  ) async {
    final auth = Get.put(AuthController(authRepository: repository));
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: TextButton(onPressed: auth.signOut, child: const Text('Leave')),
        ),
        getPages: [
          GetPage(
            name: AppRoutes.welcome,
            page: () => const Scaffold(body: Text('Welcome screen')),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    return auth;
  }

  for (final user in [
    MockAuthRepository.studentDemo,
    MockAuthRepository.parentDemo,
    MockAuthRepository.driverDemo,
    MockAuthRepository.adminDemo,
    MockAuthRepository.pendingDemo,
    MockAuthRepository.disabledDemo,
    MockAuthRepository.unauthorizedDemo,
  ]) {
    testWidgets(
      '${user.role.name}/${user.status.name} sign-out requires confirmation',
      (tester) async {
        final repository = _AuthRepository();
        final auth = await mount(tester, repository);
        auth.currentUser.value = user;
        await tester.tap(find.text('Leave'));
        await tester.pumpAndSettle();
        expect(find.text('Sign out?'), findsOneWidget);
        expect(repository.signOutCalls, 0);
        expect(auth.currentUser.value, user);
        // Repeated requests must not stack dialogs or sign out twice.
        await auth.signOut();
        expect(find.byType(SignOutDialog), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(auth.currentUser.value, user);
        expect(repository.signOutCalls, 0);
        await tester.tap(find.text('Leave'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('confirm-sign-out')));
        await tester.pumpAndSettle();
        expect(repository.signOutCalls, 1);
        expect(auth.currentUser.value, isNull);
        expect(find.text('Welcome screen'), findsOneWidget);
      },
    );
  }

  testWidgets('Dismissing sign-out keeps session and allows retry', (
    tester,
  ) async {
    final repository = _AuthRepository();
    final auth = await mount(tester, repository);
    auth.currentUser.value = MockAuthRepository.studentDemo;
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(repository.signOutCalls, 0);
    expect(auth.currentUser.value, isNotNull);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsNothing);
    expect(repository.signOutCalls, 0);
  });

  testWidgets('Failed sign-out preserves session and allows retry', (
    tester,
  ) async {
    final repository = _AuthRepository()..fail = true;
    final auth = await mount(tester, repository);
    auth.currentUser.value = MockAuthRepository.studentDemo;
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-sign-out')));
    await tester.pumpAndSettle();
    expect(auth.currentUser.value, MockAuthRepository.studentDemo);
    expect(auth.isLoading.value, isFalse);
    expect(find.text('Unable to sign out. Please try again.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    repository.fail = false;
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome screen'), findsOneWidget);
    expect(repository.signOutCalls, 2);
  });
}
