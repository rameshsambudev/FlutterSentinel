import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_sentinel/flutter_sentinel.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('FlutterSentinel initializes correctly', (tester) async {
    final sentinel = await FlutterSentinel.init(
      const FlutterSentinelConfig(
        enableConsoleOutput: true,
        captureFlutterErrors: false,
        captureZoneErrors: false,
      ),
    );

    expect(sentinel, isNotNull);
    sentinel.info('Integration test log');
    expect(sentinel.queueLength, greaterThan(0));

    await sentinel.dispose();
  });
}
