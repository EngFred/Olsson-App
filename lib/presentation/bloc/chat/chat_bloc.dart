import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:olsson_app/core/utils/app_logger.dart';
import '../../../domain/entities/chat_entities.dart';
import '../../../domain/usecases/chat_usecases.dart';

// ── Events ────────────────────────────────────────────────────────────────
abstract class ChatEvent {}

class LoadChatHistoryEvent extends ChatEvent {
  final String sessionId;
  LoadChatHistoryEvent(this.sessionId);
}

class StartNewChatEvent extends ChatEvent {}

class SendUserMessageEvent extends ChatEvent {
  final String message;
  final String? imageData;
  final String? replyToId;
  SendUserMessageEvent({
    required this.message,
    this.imageData,
    this.replyToId,
  });
}

class SelectModelEvent extends ChatEvent {
  final ModelChoice model;
  SelectModelEvent(this.model);
}

class VerifyIdentityEvent extends ChatEvent {
  final String answer;
  VerifyIdentityEvent(this.answer);
}

class RetryLastTurnEvent extends ChatEvent {}

class SetReplyingToEvent extends ChatEvent {
  final ChatMessage? message;
  SetReplyingToEvent(this.message);
}

// ── State ─────────────────────────────────────────────────────────────────
class ChatState {
  final String? sessionId;
  final List<ChatMessage> messages;
  final bool isLoading;
  final bool isSendingMessage;
  final bool isVerified;
  final ModelChoice selectedModel;
  final ChatMessage? replyingToMessage;
  final String? errorMessage;

  const ChatState({
    this.sessionId,
    this.messages = const [],
    this.isLoading = false,
    this.isSendingMessage = false,
    this.isVerified = true,
    this.selectedModel = ModelChoice.defaultValue,
    this.replyingToMessage,
    this.errorMessage,
  });

  ChatState copyWith({
    String? sessionId,
    List<ChatMessage>? messages,
    bool? isLoading,
    bool? isSendingMessage,
    bool? isVerified,
    ModelChoice? selectedModel,
    ChatMessage? replyingToMessage,
    bool clearReplyingTo = false,
    String? errorMessage,
  }) {
    return ChatState(
      sessionId: sessionId ?? this.sessionId,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSendingMessage: isSendingMessage ?? this.isSendingMessage,
      isVerified: isVerified ?? this.isVerified,
      selectedModel: selectedModel ?? this.selectedModel,
      replyingToMessage: clearReplyingTo ? null : (replyingToMessage ?? this.replyingToMessage),
      errorMessage: errorMessage,
    );
  }
}

// ── BLoC ──────────────────────────────────────────────────────────────────
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final SendMessageUseCase sendMessageUseCase;
  final VerifySessionUseCase verifySessionUseCase;
  final RetryTurnUseCase retryTurnUseCase;
  final GetSessionHistoryUseCase getSessionHistoryUseCase;

  ChatBloc({
    required this.sendMessageUseCase,
    required this.verifySessionUseCase,
    required this.retryTurnUseCase,
    required this.getSessionHistoryUseCase,
  }) : super(const ChatState()) {
    on<StartNewChatEvent>(_onStartNewChat);
    on<LoadChatHistoryEvent>(_onLoadChatHistory);
    on<SelectModelEvent>(_onSelectModel);
    on<SetReplyingToEvent>(_onSetReplyingTo);
    on<SendUserMessageEvent>(_onSendUserMessage);
    on<VerifyIdentityEvent>(_onVerifyIdentity);
    on<RetryLastTurnEvent>(_onRetryLastTurn);
  }

  void _onStartNewChat(StartNewChatEvent event, Emitter<ChatState> emit) {
    AppLogger.log.i('💬 [ChatBloc] Starting new chat session');
    emit(const ChatState(
      sessionId: null,
      messages: [],
      isLoading: false,
      isVerified: false,
      selectedModel: ModelChoice.defaultValue,
      replyingToMessage: null,
    ));
  }

  void _onSelectModel(SelectModelEvent event, Emitter<ChatState> emit) {
    AppLogger.log.i('🤖 [ChatBloc] Model selected: ${event.model.title} (${event.model.key})');
    emit(state.copyWith(selectedModel: event.model));
  }

  void _onSetReplyingTo(SetReplyingToEvent event, Emitter<ChatState> emit) {
    if (event.message == null) {
      emit(state.copyWith(clearReplyingTo: true));
    } else {
      AppLogger.log.d('↩️ [ChatBloc] Replying to message: ${event.message!.id}');
      emit(state.copyWith(replyingToMessage: event.message));
    }
  }

  Future<void> _onLoadChatHistory(LoadChatHistoryEvent event, Emitter<ChatState> emit) async {
    AppLogger.log.i('📜 [ChatBloc] Loading chat history for session: ${event.sessionId}');
    emit(state.copyWith(sessionId: event.sessionId, messages: [], isLoading: true));
    final result = await getSessionHistoryUseCase(event.sessionId);
    result.fold(
      (failure) {
        AppLogger.log.e('❌ [ChatBloc LoadHistory Failure]: ${failure.message}');
        emit(state.copyWith(isLoading: false, errorMessage: failure.message));
      },
      (messages) {
        AppLogger.log.d('✅ [ChatBloc LoadHistory Success]: ${messages.length} messages loaded');
        emit(state.copyWith(
          sessionId: event.sessionId,
          messages: messages,
          isLoading: false,
          isVerified: true,
        ));
      },
    );
  }

  Future<void> _onSendUserMessage(SendUserMessageEvent event, Emitter<ChatState> emit) async {
    AppLogger.log.i('📤 [ChatBloc] Sending user message: "${event.message}" | Model: ${state.selectedModel.key}');
    
    // Add user message optimistically
    final tempUserMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      content: event.message,
      imageUrl: event.imageData,
      replyToId: event.replyToId,
      replyToContent: state.replyingToMessage?.content,
      createdAt: DateTime.now(),
    );

    final updatedMessages = List<ChatMessage>.from(state.messages)..add(tempUserMsg);
    emit(state.copyWith(
      messages: updatedMessages,
      isSendingMessage: true,
      clearReplyingTo: true,
    ));

    final result = await sendMessageUseCase(
      sessionId: state.sessionId,
      message: event.message,
      imageData: event.imageData,
      model: state.selectedModel,
      replyToId: event.replyToId,
    );

    result.fold(
      (failure) {
        AppLogger.log.e('🚨 [ChatBloc SendMessage Failure]: ${failure.message}');
        emit(state.copyWith(
          isSendingMessage: false,
          errorMessage: failure.message,
        ));
      },
      (assistantMsg) {
        AppLogger.log.d('🤖 [ChatBloc SendMessage Success] Responded by: ${assistantMsg.respondedBy}');
        final withBotMsg = List<ChatMessage>.from(state.messages)..add(assistantMsg);
        final verified = assistantMsg.respondedBy != 'Olsson Security Gatekeeper' ||
            !assistantMsg.content.contains('Identity Verification Required');

        emit(state.copyWith(
          sessionId: assistantMsg.sessionId ?? state.sessionId,
          messages: withBotMsg,
          isSendingMessage: false,
          isVerified: verified,
        ));
      },
    );
  }

  Future<void> _onVerifyIdentity(VerifyIdentityEvent event, Emitter<ChatState> emit) async {
    if (state.sessionId == null) return;
    AppLogger.log.i('🔐 [ChatBloc] Submitting identity verification for session: ${state.sessionId}');
    emit(state.copyWith(isLoading: true));

    final result = await verifySessionUseCase(sessionId: state.sessionId!, answer: event.answer);
    await result.fold(
      (failure) async {
        AppLogger.log.e('❌ [ChatBloc Verify Failure]: ${failure.message}');
        emit(state.copyWith(isLoading: false, errorMessage: failure.message));
      },
      (isVerified) async {
        AppLogger.log.d('✅ [ChatBloc Verify Result]: isVerified = $isVerified');
        if (isVerified) {
          emit(state.copyWith(
            isLoading: true,
            isVerified: true,
            errorMessage: null,
          ));

          // Automatically retry/unlock the first response turn from Olsson AI
          final retryResult = await retryTurnUseCase(
            sessionId: state.sessionId!,
            model: state.selectedModel,
          );

          retryResult.fold(
            (fail) {
              AppLogger.log.e('❌ [ChatBloc Post-Verify Retry Failure]: ${fail.message}');
              emit(state.copyWith(isLoading: false, errorMessage: fail.message));
            },
            (aiMsg) {
              AppLogger.log.d('🤖 [ChatBloc Post-Verify Success]: ${aiMsg.respondedBy}');
              // Replace the security gatekeeper challenge bubble with the real AI answer
              final updatedMsgs = state.messages
                  .where((m) => m.respondedBy != 'Olsson Security Gatekeeper' && !m.content.contains('Identity Verification Required'))
                  .toList()
                ..add(aiMsg);

              emit(state.copyWith(
                messages: updatedMsgs,
                isLoading: false,
                isVerified: true,
              ));
            },
          );
        } else {
          emit(state.copyWith(
            isLoading: false,
            isVerified: false,
            errorMessage: 'Verification failed. Incorrect answer.',
          ));
        }
      },
    );
  }

  Future<void> _onRetryLastTurn(RetryLastTurnEvent event, Emitter<ChatState> emit) async {
    if (state.sessionId == null) return;
    AppLogger.log.i('🔄 [ChatBloc] Retrying last turn with model: ${state.selectedModel.key}');
    emit(state.copyWith(isSendingMessage: true));

    final result = await retryTurnUseCase(
      sessionId: state.sessionId!,
      model: state.selectedModel,
    );

    result.fold(
      (failure) {
        AppLogger.log.e('❌ [ChatBloc Retry Failure]: ${failure.message}');
        emit(state.copyWith(isSendingMessage: false, errorMessage: failure.message));
      },
      (assistantMsg) {
        AppLogger.log.d('✅ [ChatBloc Retry Success] Regenerated by: ${assistantMsg.respondedBy}');
        final updated = List<ChatMessage>.from(state.messages);
        if (updated.isNotEmpty && !updated.last.isUser) {
          updated.removeLast();
        }
        updated.add(assistantMsg);

        emit(state.copyWith(
          messages: updated,
          isSendingMessage: false,
        ));
      },
    );
  }
}
