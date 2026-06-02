import 'flutter_sentinel_level.dart';
import 'queue/queue_config.dart';
import 'exporters/flutter_sentinel_exporter.dart';

/// Configuration for FlutterSentinel.
class FlutterSentinelConfig {
  /// Minimum level to capture events.
  final FlutterSentinelLevel minLevel;

  /// Maximum breadcrumbs to retain per session.
  final int maxBreadcrumbs;

  /// Whether to capture uncaught Flutter errors automatically.
  final bool captureFlutterErrors;

  /// Whether to capture uncaught platform errors (zone errors).
  final bool captureZoneErrors;

  /// Queue configuration for batching and persistence.
  final QueueConfig queueConfig;

  /// List of exporters to send events to.
  final List<FlutterSentinelExporter> exporters;

  /// Whether to print events to console (debug mode).
  final bool enableConsoleOutput;

  const FlutterSentinelConfig({
    this.minLevel = FlutterSentinelLevel.debug,
    this.maxBreadcrumbs = 50,
    this.captureFlutterErrors = true,
    this.captureZoneErrors = true,
    this.queueConfig = const QueueConfig(),
    this.exporters = const [],
    this.enableConsoleOutput = true,
  });
}
