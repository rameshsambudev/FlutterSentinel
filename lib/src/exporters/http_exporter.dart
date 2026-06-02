import 'dart:convert';
import 'package:http/http.dart' as http;
import '../flutter_sentinel_event.dart';
import 'flutter_sentinel_exporter.dart';

/// Exports events to a custom HTTP endpoint.
/// Users can plug in their own backend URL.
class HttpExporter extends FlutterSentinelExporter {
  final String endpoint;
  final Map<String, String>? headers;
  final Duration timeout;

  HttpExporter({
    required this.endpoint,
    this.headers,
    this.timeout = const Duration(seconds: 10),
  });

  @override
  String get name => 'http';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> export(List<FlutterSentinelEvent> events) async {
    try {
      final payload = jsonEncode(events.map((e) => e.toMap()).toList());

      final response = await http
          .post(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'application/json', ...?headers},
            body: payload,
          )
          .timeout(timeout);

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> dispose() async {}
}
