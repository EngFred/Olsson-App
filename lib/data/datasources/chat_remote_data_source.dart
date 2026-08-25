import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/chat_entities.dart';
import '../models/chat_models.dart';

abstract class ChatRemoteDataSource {
  Future<ChatMessageModel> sendMessage({
    required String? sessionId,
    required String message,
    String? imageData,
    ModelChoice model = ModelChoice.defaultValue,
    String? replyToId,
  });

  Future<bool> verifySession({
    required String sessionId,
    required String answer,
  });

  Future<ChatMessageModel> retryTurn({
    required String sessionId,
    ModelChoice model = ModelChoice.defaultValue,
  });

  Future<List<ChatSessionInfoModel>> getSessions();

  Future<List<ChatMessageModel>> getSessionHistory(String sessionId);

  Future<bool> deleteSession(String sessionId);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final Dio dio;

  ChatRemoteDataSourceImpl({required this.dio});

  @override
  Future<ChatMessageModel> sendMessage({
    required String? sessionId,
    required String message,
    String? imageData,
    ModelChoice model = ModelChoice.defaultValue,
    String? replyToId,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.chatEndpoint,
        data: {
          if (sessionId != null) 'session_id': sessionId,
          'message': message,
          if (imageData != null) 'image_data': imageData,
          'model': model.key,
          if (replyToId != null) 'reply_to_id': replyToId,
        },
      );

      final data = response.data as Map<String, dynamic>;
      return ChatMessageModel.fromJson(data);
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data?['detail']?.toString() ?? e.message ?? 'Server error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<bool> verifySession({
    required String sessionId,
    required String answer,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.verifyEndpoint,
        data: {
          'session_id': sessionId,
          'answer': answer,
        },
      );

      final data = response.data as Map<String, dynamic>;
      return data['is_verified'] as bool? ?? false;
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data?['detail']?.toString() ?? e.message ?? 'Verification failed');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<ChatMessageModel> retryTurn({
    required String sessionId,
    ModelChoice model = ModelChoice.defaultValue,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.retryEndpoint,
        data: {
          'session_id': sessionId,
          'model': model.key,
        },
      );

      final data = response.data as Map<String, dynamic>;
      return ChatMessageModel.fromJson(data);
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data?['detail']?.toString() ?? e.message ?? 'Retry failed');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<ChatSessionInfoModel>> getSessions() async {
    try {
      final response = await dio.get(ApiConstants.sessionsEndpoint);
      final list = response.data as List<dynamic>;
      return list.map((item) => ChatSessionInfoModel.fromJson(item as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data?['detail']?.toString() ?? e.message ?? 'Failed to load sessions');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<ChatMessageModel>> getSessionHistory(String sessionId) async {
    try {
      final response = await dio.get('${ApiConstants.sessionsEndpoint}/$sessionId');
      final data = response.data as Map<String, dynamic>;
      final messagesList = data['messages'] as List<dynamic>? ?? [];
      return messagesList.map((m) => ChatMessageModel.fromJson(m as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data?['detail']?.toString() ?? e.message ?? 'Failed to load chat history');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<bool> deleteSession(String sessionId) async {
    try {
      await dio.delete('${ApiConstants.sessionsEndpoint}/$sessionId');
      return true;
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data?['detail']?.toString() ?? e.message ?? 'Failed to delete session');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
