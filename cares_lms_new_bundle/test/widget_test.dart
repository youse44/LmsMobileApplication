// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import 'package:cares_lms_new/main.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    // get_storage relies on path_provider; in widget tests we mock it.
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getApplicationDocumentsDirectory':
        case 'getTemporaryDirectory':
        case 'getApplicationSupportDirectory':
          return '.dart_tool/test';
        default:
          return null;
      }
    });

    await GetStorage.init();
  });

  testWidgets('App boots (smoke test)', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // Allow splash timers/navigation to run.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // We don't assert on specific UI text (it changes by design),
    // just that the root app builds without throwing.
    expect(find.byType(MyApp), findsOneWidget);
  });
}
