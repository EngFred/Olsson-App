import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/chat_entities.dart';
import '../../../domain/usecases/chat_usecases.dart';

abstract class SessionsEvent {}

class LoadSessionsEvent extends SessionsEvent {}

class DeleteSessionEvent extends SessionsEvent {
  final String sessionId;
  DeleteSessionEvent(this.sessionId);
}

class SessionsState {
  final List<ChatSessionInfo> sessions;
  final bool isLoading;
  final String? errorMessage;

  const SessionsState({
    this.sessions = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  SessionsState copyWith({
    List<ChatSessionInfo>? sessions,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SessionsState(
      sessions: sessions ?? this.sessions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class SessionsBloc extends Bloc<SessionsEvent, SessionsState> {
  final GetSessionsUseCase getSessionsUseCase;
  final DeleteSessionUseCase deleteSessionUseCase;

  SessionsBloc({
    required this.getSessionsUseCase,
    required this.deleteSessionUseCase,
  }) : super(const SessionsState()) {
    on<LoadSessionsEvent>(_onLoadSessions);
    on<DeleteSessionEvent>(_onDeleteSession);
  }

  Future<void> _onLoadSessions(LoadSessionsEvent event, Emitter<SessionsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final result = await getSessionsUseCase();
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (sessions) => emit(state.copyWith(isLoading: false, sessions: sessions)),
    );
  }

  Future<void> _onDeleteSession(DeleteSessionEvent event, Emitter<SessionsState> emit) async {
    final result = await deleteSessionUseCase(event.sessionId);
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (_) {
        final updated = state.sessions.where((s) => s.id != event.sessionId).toList();
        emit(state.copyWith(sessions: updated));
      },
    );
  }
}
