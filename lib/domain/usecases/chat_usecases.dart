import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/chat_entities.dart';
import '../repositories/chat_repository.dart';

class SendMessageUseCase {
  final ChatRepository repository;
  SendMessageUseCase(this.repository);

  Future<Either<Failure, ChatMessage>> call({
    required String? sessionId,
    required String message,
    String? imageData,
    ModelChoice model = ModelChoice.defaultValue,
    String? replyToId,
  }) {
    return repository.sendMessage(
      sessionId: sessionId,
      message: message,
      imageData: imageData,
      model: model,
      replyToId: replyToId,
    );
  }
}

class VerifySessionUseCase {
  final ChatRepository repository;
  VerifySessionUseCase(this.repository);

  Future<Either<Failure, bool>> call({
    required String sessionId,
    required String answer,
  }) {
    return repository.verifySession(sessionId: sessionId, answer: answer);
  }
}

class RetryTurnUseCase {
  final ChatRepository repository;
  RetryTurnUseCase(this.repository);

  Future<Either<Failure, ChatMessage>> call({
    required String sessionId,
    ModelChoice model = ModelChoice.defaultValue,
  }) {
    return repository.retryTurn(sessionId: sessionId, model: model);
  }
}

class GetSessionsUseCase {
  final ChatRepository repository;
  GetSessionsUseCase(this.repository);

  Future<Either<Failure, List<ChatSessionInfo>>> call() {
    return repository.getSessions();
  }
}

class GetSessionHistoryUseCase {
  final ChatRepository repository;
  GetSessionHistoryUseCase(this.repository);

  Future<Either<Failure, List<ChatMessage>>> call(String sessionId) {
    return repository.getSessionHistory(sessionId);
  }
}

class DeleteSessionUseCase {
  final ChatRepository repository;
  DeleteSessionUseCase(this.repository);

  Future<Either<Failure, bool>> call(String sessionId) {
    return repository.deleteSession(sessionId);
  }
}
