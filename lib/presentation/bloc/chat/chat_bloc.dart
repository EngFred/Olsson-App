import 'package:flutter_bloc/flutter_bloc.dart';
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
  final bool isVerified;
  final ModelChoice selectedModel;
  final ChatMessage? replyingToMessage;
  final String? errorMessage;

  const ChatState({
    this.sessionId,
    this.messages = const [],
    this.isLoading = false,
    this.isVerified = true,
    this.selectedModel = ModelChoice.defaultValue,
    this.replyingToMessage,
    this.errorMessage,
  });

  ChatState copyWith({
    String? sessionId,
    List<ChatMessage>? messages,
    bool? isLoading,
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
    emit(state.copyWith(selectedModel: event.model));
  }

  void _onSetReplyingTo(SetReplyingToEvent event, Emitter<ChatState> emit) {
    if (event.message == null) {
      emit(state.copyWith(clearReplyingTo: true));
    } else {
      emit(state.copyWith(replyingToMessage: event.message));
    }
  }

  Future<void> _onLoadChatHistory(LoadChatHistoryEvent event, Emitter<ChatState> emit) async {
    emit(state.copyWith(sessionId: event.sessionId, isLoading: true));
    final result = await getSessionHistoryUseCase(event.sessionId);
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (messages) => emit(state.copyWith(
        sessionId: event.sessionId,
        messages: messages,
        isLoading: false,
        isVerified: true,
      )),
    );
  }

  Future<void> _onSendUserMessage(SendUserMessageEvent event, Emitter<ChatState> emit) async {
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
      isLoading: true,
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
        emit(state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        ));
      },
      (assistantMsg) {
        final withBotMsg = List<ChatMessage>.from(state.messages)..add(assistantMsg);
        final verified = assistantMsg.respondedBy != 'Olsson Security Gatekeeper' ||
            !assistantMsg.content.contains('Identity Verification Required');

        emit(state.copyWith(
          sessionId: state.sessionId,
          messages: withBotMsg,
          isLoading: false,
          isVerified: verified,
        ));
      },
    );
  }

  Future<void> _onVerifyIdentity(VerifyIdentityEvent event, Emitter<ChatState> emit) async {
    if (state.sessionId == null) return;
    emit(state.copyWith(isLoading: true));

    final result = await verifySessionUseCase(sessionId: state.sessionId!, answer: event.answer);
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (isVerified) {
        emit(state.copyWith(
          isLoading: false,
          isVerified: isVerified,
          errorMessage: isVerified ? null : 'Verification failed. Try again.',
        ));
      },
    );
  }

  Future<void> _onRetryLastTurn(RetryLastTurnEvent event, Emitter<ChatState> emit) async {
    if (state.sessionId == null) return;
    emit(state.copyWith(isLoading: true));

    final result = await retryTurnUseCase(
      sessionId: state.sessionId!,
      model: state.selectedModel,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (assistantMsg) {
        final withBotMsg = List<ChatMessage>.from(state.messages)..add(assistantMsg);
        emit(state.copyWith(
          messages: withBotMsg,
          isLoading: false,
        ));
      },
    );
  }
}
