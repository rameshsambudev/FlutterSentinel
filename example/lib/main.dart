import 'package:flutter/material.dart';
import 'package:flutter_sentinel/flutter_sentinel.dart';

void main() {
  FlutterSentinel.runGuarded(
    const FlutterSentinelConfig(
      minLevel: FlutterSentinelLevel.debug,
      enableConsoleOutput: true,
      queueConfig: QueueConfig(
        batchSize: 10,
        flushIntervalSeconds: 15,
        persistToDisk: true,
      ),
      // Add exporters here:
      // exporters: [
      //   HttpExporter(endpoint: 'https://your-backend.com/events'),
      // ],
    ),
    () => runApp(const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: const HomeScreen());
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FlutterSentinel Demo')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                FlutterSentinel.instance.setScreen('HomeScreen');
                FlutterSentinel.instance.info('Home button tapped', tag: 'UI');
                FlutterSentinel.instance.addBreadcrumb(
                  'Tapped home button',
                  category: 'ui',
                );
              },
              child: const Text('Log Info'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                try {
                  throw Exception('Test crash');
                } catch (e, stack) {
                  FlutterSentinel.instance.captureError(
                    e,
                    stackTrace: stack,
                    tag: 'Demo',
                  );
                }
              },
              child: const Text('Trigger Error'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await FlutterSentinel.instance.flush();
              },
              child: const Text('Force Flush Queue'),
            ),
          ],
        ),
      ),
    );
  }
}
