import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_sentinel/flutter_sentinel.dart';

void main() {
  test('FlutterSentinelEvent serialization roundtrip', () {
    final event = FlutterSentinelEvent(
      id: 'test-123',
      level: FlutterSentinelLevel.error,
      message: 'Something went wrong',
      tag: 'test',
      data: {'key': 'value'},
      breadcrumbs: [Breadcrumb(message: 'User tapped button', category: 'ui')],
    );

    final map = event.toMap();
    final restored = FlutterSentinelEvent.fromMap(map);

    expect(restored.id, event.id);
    expect(restored.level, event.level);
    expect(restored.message, event.message);
    expect(restored.tag, event.tag);
    expect(restored.breadcrumbs.length, 1);
  });

  test('FlutterSentinelContext tracks user and screen', () {
    final ctx = FlutterSentinelContext();
    ctx.setUser(id: 'u1', name: 'Test User');
    ctx.setScreen('HomeScreen');

    final map = ctx.toMap();
    expect(map['userId'], 'u1');
    expect(map['userName'], 'Test User');
    expect(map['screen'], 'HomeScreen');
  });

  test('Breadcrumb serialization', () {
    final crumb = Breadcrumb(
      message: 'Clicked login',
      category: 'action',
      data: {'button': 'login_btn'},
    );

    final map = crumb.toMap();
    final restored = Breadcrumb.fromMap(map);

    expect(restored.message, crumb.message);
    expect(restored.category, crumb.category);
  });
}
