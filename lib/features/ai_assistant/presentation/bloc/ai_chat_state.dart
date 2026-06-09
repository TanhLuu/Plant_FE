part of 'ai_chat_bloc.dart';

enum ChatStatus { initial, loading, success, error }

class ChatMessageEntity {
  final String id;
  final String message;
  final DateTime timestamp;
  final bool isUser;

  const ChatMessageEntity({
    required this.id,
    required this.message,
    required this.timestamp,
    required this.isUser,
  });
}

class AIChatState extends Equatable {
  final ChatStatus status;
  final List<ChatMessageEntity> messages;
  final String? errorMessage;

  const AIChatState({
    this.status = ChatStatus.initial,
    this.messages = const [],
    this.errorMessage,
  });

  AIChatState copyWith({
    ChatStatus? status,
    List<ChatMessageEntity>? messages,
    String? errorMessage,
  }) {
    return AIChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, messages, errorMessage];
}
