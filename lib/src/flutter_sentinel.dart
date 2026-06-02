import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'breadcrumb.dart';
import 'exporters/console_exporter.dart';
import 'flutter_sentinel_config.dart';
import 'flutter_sentinel_context.dart';
import 'flutter_sentinel_event.dart';
import 'flutter_sentinel_level.dart';
import 'queue/event_queue.dart';

/// FlutterSentinel — local-first, queue-based observability for Flutter.
class FlutterSentinel {
  static FlutterSentinel? _instance;
  static FlutterSentinel get instance => _instance!;

  final FlutterSentinelConfig config;
  final FlutterSentinelContext context = FlutterSentinelContext();
  final List<Breadcrumb> _breadcrumbs = [];
  late final EventQueue _queue;
  final _uuid = const Uuid();

  FlutterSentinel._(this.config);

  /// Initialize FlutterSentinel. Call this in main() before runApp().
  static Future<FlutterSentinel> init(FlutterSentinelConfig config) async {
    final sentinel = FlutterSentinel._(config);

    // Build exporter list
    final exporters = [...config.exporters];
    if (config.enableConsoleOutput) {
      exporters.insert(0, ConsoleExporter());
    }

    // Initialize all exporters
    for (final exporter in exporters) {
      await exporter.initialize();
    }

    // Setup queue
    sentinel._queue = EventQueue(
      config: config.queueConfig,
      exporters: exporters,
    );
    sentinel._queue.start();

    // Capture Flutter framework errors
    if (config.captureFlutterErrors) {
      FlutterError.onError = (details) {
        sentinel.captureError(
          details.exception,
          stackTrace: details.stack,
          tag: 'FlutterError',
          data: {
            'library': details.library,
            'context': details.context?.toString(),
          },
        );
      };
    }

    _instance = sentinel;
    return sentinel;
  }

  /// Run your app inside a guarded zone to catch uncaught async errors.
  static Future<void> runGuarded(
    FlutterSentinelConfig config,
    FutureOr<void> Function() appRunner,
  ) async {
    await runZonedGuarded(
      () async {
        await init(config);
        await appRunner();
      },
      (error, stack) {
        _instance?.captureError(error, stackTrace: stack, tag: 'ZoneError');
      },
    );
  }

  // ─── Logging API ───────────────────────────────────────────

  void debug(String message, {String? tag, Map<String, dynamic>? data}) =>
      _capture(FlutterSentinelLevel.debug, message, tag: tag, data: data);

  void info(String message, {String? tag, Map<String, dynamic>? data}) =>
      _capture(FlutterSentinelLevel.info, message, tag: tag, data: data);

  void warning(String message, {String? tag, Map<String, dynamic>? data}) =>
      _capture(FlutterSentinelLevel.warning, message, tag: tag, data: data);

  void error(String message, {String? tag, Map<String, dynamic>? data}) =>
      _capture(FlutterSentinelLevel.error, message, tag: tag, data: data);

  void fatal(String message, {String? tag, Map<String, dynamic>? data}) =>
      _capture(FlutterSentinelLevel.fatal, message, tag: tag, data: data);

  // ─── Error Capture ─────────────────────────────────────────

  void captureError(
    Object error, {
    StackTrace? stackTrace,
    String? tag,
    Map<String, dynamic>? data,
  }) {
    _capture(
      FlutterSentinelLevel.error,
      error.toString(),
      error: error,
      stackTrace: stackTrace,
      tag: tag,
      data: data,
    );
  }

  void captureFatal(
    Object error, {
    StackTrace? stackTrace,
    String? tag,
    Map<String, dynamic>? data,
  }) {
    _capture(
      FlutterSentinelLevel.fatal,
      error.toString(),
      error: error,
      stackTrace: stackTrace,
      tag: tag,
      data: data,
    );
  }

  // ─── Breadcrumbs ───────────────────────────────────────────

  void addBreadcrumb(
    String message, {
    String? category,
    Map<String, dynamic>? data,
  }) {
    final crumb = Breadcrumb(message: message, category: category, data: data);
    _breadcrumbs.add(crumb);

    if (_breadcrumbs.length > config.maxBreadcrumbs) {
      _breadcrumbs.removeAt(0);
    }
  }

  List<Breadcrumb> get breadcrumbs => List.unmodifiable(_breadcrumbs);

  // ─── Context ───────────────────────────────────────────────

  void setUser({String? id, String? name, String? email}) {
    context.setUser(id: id, name: name, email: email);
  }

  void setScreen(String screenName) {
    context.setScreen(screenName);
    addBreadcrumb('Navigated to $screenName', category: 'navigation');
  }

  // ─── Queue Control ─────────────────────────────────────────

  /// Force flush the queue (useful before app close).
  Future<void> flush() => _queue.flush();

  /// Current queue size.
  int get queueLength => _queue.length;

  // ─── Dispose ───────────────────────────────────────────────

  Future<void> dispose() async {
    await _queue.dispose();
    _instance = null;
  }

  // ─── Internal ──────────────────────────────────────────────

  void _capture(
    FlutterSentinelLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
    Map<String, dynamic>? data,
  }) {
    if (level.index < config.minLevel.index) return;

    final event = FlutterSentinelEvent(
      id: _uuid.v4(),
      level: level,
      message: message,
      error: error,
      stackTrace: stackTrace,
      data: data,
      breadcrumbs: List.from(_breadcrumbs),
      context: context.toMap(),
      tag: tag,
    );

    _queue.enqueue(event);
  }
}
