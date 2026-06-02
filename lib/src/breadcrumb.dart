/// A breadcrumb represents a single step in the user's journey.
class Breadcrumb {
  final String message;
  final String? category;
  final Map<String, dynamic>? data;
  final DateTime timestamp;

  Breadcrumb({
    required this.message,
    this.category,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'message': message,
    'category': category,
    'data': data,
    'timestamp': timestamp.toIso8601String(),
  };

  factory Breadcrumb.fromMap(Map<String, dynamic> map) => Breadcrumb(
    message: map['message'] as String,
    category: map['category'] as String?,
    data: map['data'] as Map<String, dynamic>?,
    timestamp: DateTime.parse(map['timestamp'] as String),
  );
}
