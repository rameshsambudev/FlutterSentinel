# FlutterSentinel

Local-first, queue-based observability SDK for Flutter. Unified logging, crash reporting, breadcrumbs, and event tracking with pluggable exporters.

## Features

- **Unified Logging API** — `debug`, `info`, `warning`, `error`, `fatal`
- **Automatic Crash Capture** — Flutter errors + zone (async) errors
- **Breadcrumb Tracking** — track user journey steps
- **Context Injection** — attach user, screen, and custom data to every event
- **Persistent Local Queue** — batching, retry, offline buffering
- **Pluggable Exporters** — ship with `ConsoleExporter` and `HttpExporter`, or write your own
- **No Backend Required** — works standalone; add your own backend when ready

## Architecture

```
App → FlutterSentinel API → Local Queue (persistent) → Exporters (pluggable)
                                  ↓
                       [disk backup / offline buffer]
```

## Installation

```yaml
dependencies:
  flutter_sentinel:
    path: ./flutter_sentinel  # or publish to pub.dev
```

## Quick Start

```dart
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
    ),
    () => runApp(const MyApp()),
  );
}
```

## Logging

```dart
FlutterSentinel.instance.debug('Loading user data', tag: 'UserRepo');
FlutterSentinel.instance.info('User logged in', data: {'userId': '123'});
FlutterSentinel.instance.warning('API response slow', tag: 'Network');
FlutterSentinel.instance.error('Failed to save', tag: 'Storage');
FlutterSentinel.instance.fatal('Database corrupted');
```

## Error Capture

```dart
try {
  await riskyOperation();
} catch (e, stack) {
  FlutterSentinel.instance.captureError(e, stackTrace: stack, tag: 'Payment');
}
```

## Breadcrumbs

```dart
FlutterSentinel.instance.addBreadcrumb('Tapped checkout', category: 'ui');
FlutterSentinel.instance.addBreadcrumb('API call started', category: 'network');
```

## Context

```dart
// Set user context (attached to all events)
FlutterSentinel.instance.setUser(id: 'u123', name: 'John');

// Track screen navigation (auto-adds breadcrumb)
FlutterSentinel.instance.setScreen('CheckoutScreen');
```

## Exporters

### Console (built-in, enabled by default in debug)

Logs to the debug console with emoji-prefixed levels.

### HTTP Exporter (send to your backend)

```dart
FlutterSentinelConfig(
  exporters: [
    HttpExporter(
      endpoint: 'https://your-backend.com/api/events',
      headers: {'Authorization': 'Bearer YOUR_TOKEN'},
      timeout: Duration(seconds: 5),
    ),
  ],
)
```

### Custom Exporter

```dart
class MyCustomExporter extends FlutterSentinelExporter {
  @override
  String get name => 'custom';

  @override
  Future<void> initialize() async {
    // Setup your connection
  }

  @override
  Future<bool> export(List<FlutterSentinelEvent> events) async {
    // Send events to your service
    return true; // return false to trigger retry
  }

  @override
  Future<void> dispose() async {}
}
```

## Queue Configuration

```dart
const QueueConfig(
  batchSize: 20,            // Flush after 20 events
  flushIntervalSeconds: 30, // Or flush every 30 seconds
  maxRetries: 3,            // Retry failed exports 3 times
  persistToDisk: true,      // Survive app restarts
  maxStoredEvents: 500,     // Cap disk storage
)
```

## Manual Queue Control

```dart
// Force flush (e.g., before app close)
await FlutterSentinel.instance.flush();

// Check queue size
print(FlutterSentinel.instance.queueLength);
```

## How It Works

1. Events are captured via the logging API or automatic error handlers
2. Each event gets a UUID, timestamp, current breadcrumbs, and context attached
3. Events go into a local queue (persisted to disk if configured)
4. Queue flushes to all registered exporters on a timer or when batch size is hit
5. Failed exports are retried up to `maxRetries` times
6. If no exporters are configured, events still persist locally (useful for debug)

## License

MIT
