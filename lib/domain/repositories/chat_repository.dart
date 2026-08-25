import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/chat_entities.dart';

abstract class ChatRepository {
  Future<Either<Failure, ChatMessage>> sendMessage({
    required String? sessionId,
    required String message,
    String? imageData,
    ModelChoice model = ModelChoice.defaultValue,
    String? replyToId,
  });

  Future<Either<Failure, bool>> verifySession({
    required String sessionId,
    required String answer,
  });

  Future<Either<Failure, ChatMessage>> retryTurn({
    required String sessionId,
    ModelChoice model = ModelChoice.defaultValue,
  });

  Future<Either<Failure, List<ChatSessionInfo>>> getSessions();

  Future<Either<Failure, List<ChatMessage>>> getSessionHistory(String sessionId);

  Future<Either<Failure, bool>> deleteSession(String sessionId);
}
