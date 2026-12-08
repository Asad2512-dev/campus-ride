import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusride/core/widgets/campus_map_canvas.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  const address = 'https://www.openstreetmap.org/copyright';

  for (final outcome in [
    'success',
    'unavailable',
    'channel-error',
    'missing-plugin',
  ]) {
    testWidgets('Map attribution handles browser $outcome', (tester) async {
      MethodCall? launch;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        launch = call;
        if (outcome == 'channel-error') {
          throw PlatformException(code: 'channel-error');
        }
        return outcome == 'success';
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CampusMapCanvas(stopNames: [])),
        ),
      );
      await tester.tap(find.text('© OpenStreetMap contributors'));
      await tester.pumpAndSettle();
      expect(launch?.method, 'launch');
      expect(launch?.arguments['url'], address);
      expect(launch?.arguments['useSafariVC'], isFalse);
      expect(
        find.text('OpenStreetMap attribution'),
        outcome == 'success' ? findsNothing : findsOneWidget,
      );
      if (outcome != 'success') {
        expect(find.text(address), findsOneWidget);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(find.text('OpenStreetMap attribution'), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
