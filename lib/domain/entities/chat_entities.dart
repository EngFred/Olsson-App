enum ModelChoice {
  defaultValue('default', 'Auto Failover', 'Groq → Mistral → OpenRouter → Gemini'),
  groq('groq', 'Groq Llama', 'openai/gpt-oss-120b (Ultra Fast)'),
  mistral('mistral', 'Mistral AI', 'mistral-small-latest (Multimodal)'),
  openrouter('openrouter', 'OpenRouter', 'openrouter/free (Dynamic Router)'),
  gemini('gemini', 'Google Gemini', 'gemini-3.6-flash (Deep Reasoning & Vision)');

  final String key;
  final String title;
  final String subtitle;

  const ModelChoice(this.key, this.title, this.subtitle);

  static ModelChoice fromKey(String key) {
    return ModelChoice.values.firstWhere(
      (m) => m.key == key,
      orElse: () => ModelChoice.defaultValue,
    );
  }
}

class ChatMessage {
  final String id;
  final String? sessionId;
  final String role; // 'user' | 'assistant'
  final String content;
  final String? imageUrl;
  final String? respondedBy;
  final String? replyToId;
  final String? replyToContent;
  final DateTime createdAt;
  final bool isError;

  const ChatMessage({
    required this.id,
    this.sessionId,
    required this.role,
    required this.content,
    this.imageUrl,
    this.respondedBy,
    this.replyToId,
    this.replyToContent,
    required this.createdAt,
    this.isError = false,
  });

  bool get isUser => role == 'user';
}

class ChatSessionInfo {
  final String id;
  final String title;
  final bool isVerified;
  final int messageCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChatSessionInfo({
    required this.id,
    required this.title,
    required this.isVerified,
    required this.messageCount,
    required this.createdAt,
    required this.updatedAt,
  });
}
