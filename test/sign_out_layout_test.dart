import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusride/core/theme/app_theme.dart';
import 'package:campusride/core/widgets/sign_out_dialog.dart';

void main() {
  for (final config in [
    (const Size(390, 844), 1.0),
    (const Size(320, 568), 1.0),
    (const Size(390, 844), 2.0),
    (const Size(568, 320), 1.0),
  ]) {
    testWidgets(
      'Sign-out actions fit ${config.$1} at text scale ${config.$2}',
      (tester) async {
        tester.view.physicalSize = config.$1;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(config.$2)),
              child: child!,
            ),
            home: const Scaffold(body: SignOutDialog()),
          ),
        );
        await tester.pumpAndSettle();
        final cancel = tester.getSize(find.byType(OutlinedButton));
        final confirm = tester.getSize(find.byType(FilledButton));
        expect(cancel.width, closeTo(confirm.width, 0.1));
        expect(cancel.height, closeTo(confirm.height, 0.1));
        expect(cancel.height, greaterThanOrEqualTo(48));
        if (config.$1.width == 390 && config.$2 == 1) {
          expect(
            tester.getTopLeft(find.byType(OutlinedButton)).dy,
            tester.getTopLeft(find.byType(FilledButton)).dy,
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}
