import '../flutter_sentinel_event.dart';

/// Base class for all exporters.
/// Implement this to send events to any backend (Sentry, Crashlytics, custom HTTP, etc.)
abstract class FlutterSentinelExporter {
  /// Unique name for this exporter.
  String get name;

  /// Initialize the exporter (called once on FlutterSentinel.init).
  Future<void> initialize();

  /// Export a batch of events. Return true if successful.
  Future<bool> export(List<FlutterSentinelEvent> events);

  /// Called when FlutterSentinel is disposed.
  Future<void> dispose();
}
