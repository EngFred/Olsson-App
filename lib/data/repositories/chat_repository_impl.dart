import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;

  ChatRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ChatMessage>> sendMessage({
    required String? sessionId,
    required String message,
    String? imageData,
    ModelChoice model = ModelChoice.defaultValue,
    String? replyToId,
  }) async {
    try {
      final res = await remoteDataSource.sendMessage(
        sessionId: sessionId,
        message: message,
        imageData: imageData,
        model: model,
        replyToId: replyToId,
      );
      return Right(res);
    } on Failure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> verifySession({
    required String sessionId,
    required String answer,
  }) async {
    try {
      final res = await remoteDataSource.verifySession(
        sessionId: sessionId,
        answer: answer,
      );
      return Right(res);
    } on Failure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatMessage>> retryTurn({
    required String sessionId,
    ModelChoice model = ModelChoice.defaultValue,
  }) async {
    try {
      final res = await remoteDataSource.retryTurn(
        sessionId: sessionId,
        model: model,
      );
      return Right(res);
    } on Failure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ChatSessionInfo>>> getSessions() async {
    try {
      final res = await remoteDataSource.getSessions();
      return Right(res);
    } on Failure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ChatMessage>>> getSessionHistory(String sessionId) async {
    try {
      final res = await remoteDataSource.getSessionHistory(sessionId);
      return Right(res);
    } on Failure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteSession(String sessionId) async {
    try {
      final res = await remoteDataSource.deleteSession(sessionId);
      return Right(res);
    } on Failure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
