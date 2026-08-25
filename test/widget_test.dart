import 'package:flutter_test/flutter_test.dart';
import 'package:olsson_app/domain/entities/chat_entities.dart';

void main() {
  test('ChatMessage entity properties', () {
    final msg = ChatMessage(
      id: '1',
      role: 'user',
      content: 'Hello Olsson',
      createdAt: DateTime.now(),
    );
    expect(msg.isUser, true);
    expect(msg.content, 'Hello Olsson');
  });

  test('ModelChoice defaults to defaultValue', () {
    final model = ModelChoice.fromKey('unknown');
    expect(model, ModelChoice.defaultValue);
  });
}
