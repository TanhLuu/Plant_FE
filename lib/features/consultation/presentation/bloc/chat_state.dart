import 'package:equatable/equatable.dart';
import '../../data/models/chat_models.dart';

abstract class ChatState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatConnecting extends ChatState {}

class ChatConnected extends ChatState {
  final List<ChatMessageModel> messages;
  final bool isLoadingHistory;
  final bool isSending;
  final bool isConnected;

  ChatConnected({
    required this.messages,
    this.isLoadingHistory = false,
    this.isSending = false,
    this.isConnected = true,
  });

  ChatConnected copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoadingHistory,
    bool? isSending,
    bool? isConnected,
  }) {
    return ChatConnected(
      messages: messages ?? this.messages,
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      isSending: isSending ?? this.isSending,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  @override
  List<Object?> get props => [messages, isLoadingHistory, isSending, isConnected];
}

class ChatError extends ChatState {
  final String message;
  ChatError(this.message);
  @override
  List<Object?> get props => [message];
}

class ChatRatingSuccess extends ChatState {}

class ChatRatingError extends ChatState {
  final String message;
  ChatRatingError(this.message);
  @override
  List<Object?> get props => [message];
}
