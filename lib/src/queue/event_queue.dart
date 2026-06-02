import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../flutter_sentinel_event.dart';
import '../exporters/flutter_sentinel_exporter.dart';
import 'queue_config.dart';

/// Local queue that batches events and flushes to exporters.
/// Supports persistence, retry, and offline buffering.
class EventQueue {
  final QueueConfig config;
  final List<FlutterSentinelExporter> _exporters;
  final List<FlutterSentinelEvent> _buffer = [];
  Timer? _flushTimer;
  bool _isFlushing = false;
  int _retryCount = 0;

  EventQueue({
    required this.config,
    required List<FlutterSentinelExporter> exporters,
  }) : _exporters = exporters;

  /// Start the queue timer.
  void start() {
    _flushTimer = Timer.periodic(
      Duration(seconds: config.flushIntervalSeconds),
      (_) => flush(),
    );
    _loadPersistedEvents();
  }

  /// Add an event to the queue.
  Future<void> enqueue(FlutterSentinelEvent event) async {
    _buffer.add(event);

    if (config.persistToDisk) {
      await _persistEvents();
    }

    if (_buffer.length >= config.batchSize) {
      await flush();
    }
  }

  /// Flush all buffered events to exporters.
  Future<void> flush() async {
    if (_isFlushing || _buffer.isEmpty || _exporters.isEmpty) return;
    _isFlushing = true;

    final batch = List<FlutterSentinelEvent>.from(_buffer);

    try {
      final results = await Future.wait(_exporters.map((e) => e.export(batch)));

      if (results.every((success) => success)) {
        _buffer.removeRange(0, batch.length);
        _retryCount = 0;
        if (config.persistToDisk) await _persistEvents();
      } else {
        _retryCount++;
        if (_retryCount >= config.maxRetries) {
          if (_buffer.length > config.maxStoredEvents) {
            _buffer.removeRange(0, _buffer.length - config.maxStoredEvents);
          }
          _retryCount = 0;
        }
      }
    } catch (_) {
      _retryCount++;
    } finally {
      _isFlushing = false;
    }
  }

  /// Persist events to disk.
  Future<void> _persistEvents() async {
    try {
      final file = await _getStorageFile();
      final data = _buffer.map((e) => e.toMap()).toList();
      await file.writeAsString(jsonEncode(data));
    } catch (_) {
      // Silent fail — persistence is best-effort
    }
  }

  /// Load persisted events on startup.
  Future<void> _loadPersistedEvents() async {
    try {
      final file = await _getStorageFile();
      if (await file.exists()) {
        final content = await file.readAsString();
        final List<dynamic> data = jsonDecode(content);
        final events = data
            .map((e) => FlutterSentinelEvent.fromMap(e as Map<String, dynamic>))
            .toList();
        _buffer.insertAll(0, events);
      }
    } catch (_) {
      // Silent fail
    }
  }

  Future<File> _getStorageFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/flutter_sentinel_queue.json');
  }

  /// Stop the queue and flush remaining events.
  Future<void> dispose() async {
    _flushTimer?.cancel();
    await flush();
  }

  /// Current queue size.
  int get length => _buffer.length;
}
