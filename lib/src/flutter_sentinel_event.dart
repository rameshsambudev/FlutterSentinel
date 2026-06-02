import 'flutter_sentinel_level.dart';
import 'breadcrumb.dart';

/// Represents a single telemetry event.
class FlutterSentinelEvent {
  final String id;
  final FlutterSentinelLevel level;
  final String message;
  final Object? error;
  final StackTrace? stackTrace;
  final Map<String, dynamic>? data;
  final List<Breadcrumb> breadcrumbs;
  final Map<String, dynamic>? context;
  final DateTime timestamp;
  final String? tag;

  FlutterSentinelEvent({
    required this.id,
    required this.level,
    required this.message,
    this.error,
    this.stackTrace,
    this.data,
    this.breadcrumbs = const [],
    this.context,
    this.tag,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id,
    'level': level.name,
    'message': message,
    'error': error?.toString(),
    'stackTrace': stackTrace?.toString(),
    'data': data,
    'breadcrumbs': breadcrumbs.map((b) => b.toMap()).toList(),
    'context': context,
    'tag': tag,
    'timestamp': timestamp.toIso8601String(),
  };

  factory FlutterSentinelEvent.fromMap(Map<String, dynamic> map) =>
      FlutterSentinelEvent(
        id: map['id'] as String,
        level: FlutterSentinelLevel.values.byName(map['level'] as String),
        message: map['message'] as String,
        error: map['error'],
        data: map['data'] as Map<String, dynamic>?,
        breadcrumbs:
            (map['breadcrumbs'] as List?)
                ?.map((b) => Breadcrumb.fromMap(b as Map<String, dynamic>))
                .toList() ??
            [],
        context: map['context'] as Map<String, dynamic>?,
        tag: map['tag'] as String?,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );
}
