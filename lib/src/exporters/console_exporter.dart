import 'dart:developer' as dev;
import '../flutter_sentinel_event.dart';
import '../flutter_sentinel_level.dart';
import 'flutter_sentinel_exporter.dart';

/// Prints events to the debug console with color-coded output.
class ConsoleExporter extends FlutterSentinelExporter {
  @override
  String get name => 'console';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> export(List<FlutterSentinelEvent> events) async {
    for (final event in events) {
      final prefix = _levelPrefix(event.level);
      final buffer = StringBuffer()
        ..writeln(
          '$prefix [${event.timestamp.toIso8601String()}] ${event.message}',
        );

      if (event.tag != null) {
        buffer.writeln('  tag: ${event.tag}');
      }
      if (event.error != null) {
        buffer.writeln('  error: ${event.error}');
      }
      if (event.stackTrace != null) {
        buffer.writeln('  stackTrace: ${event.stackTrace}');
      }
      if (event.data != null && event.data!.isNotEmpty) {
        buffer.writeln('  data: ${event.data}');
      }
      if (event.breadcrumbs.isNotEmpty) {
        buffer.writeln('  breadcrumbs: ${event.breadcrumbs.length} items');
      }

      dev.log(buffer.toString(), name: 'FlutterSentinel');
    }
    return true;
  }

  String _levelPrefix(FlutterSentinelLevel level) {
    switch (level) {
      case FlutterSentinelLevel.debug:
        return '🔍 DEBUG';
      case FlutterSentinelLevel.info:
        return 'ℹ️ INFO';
      case FlutterSentinelLevel.warning:
        return '⚠️ WARN';
      case FlutterSentinelLevel.error:
        return '❌ ERROR';
      case FlutterSentinelLevel.fatal:
        return '💀 FATAL';
    }
  }

  @override
  Future<void> dispose() async {}
}
