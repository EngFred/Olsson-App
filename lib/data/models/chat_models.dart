import '../../domain/entities/chat_entities.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    super.sessionId,
    required super.role,
    required super.content,
    super.imageUrl,
    super.respondedBy,
    super.replyToId,
    super.replyToContent,
    required super.createdAt,
    super.isError,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String? ?? json['message_id'] as String? ?? '',
      sessionId: json['session_id'] as String?,
      role: json['role'] as String? ?? 'assistant',
      content: json['content'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      respondedBy: json['responded_by'] as String?,
      replyToId: json['reply_to_id'] as String?,
      replyToContent: json['reply_to_content'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'content': content,
      'image_url': imageUrl,
      'responded_by': respondedBy,
      'reply_to_id': replyToId,
      'reply_to_content': replyToContent,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ChatSessionInfoModel extends ChatSessionInfo {
  const ChatSessionInfoModel({
    required super.id,
    required super.title,
    required super.isVerified,
    required super.messageCount,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ChatSessionInfoModel.fromJson(Map<String, dynamic> json) {
    return ChatSessionInfoModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Chat',
      isVerified: json['is_verified'] as bool? ?? false,
      messageCount: json['message_count'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
