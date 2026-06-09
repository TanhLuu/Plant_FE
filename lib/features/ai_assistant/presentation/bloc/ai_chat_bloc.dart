import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/repositories/ai_assistant_repository.dart';

part 'ai_chat_event.dart';
part 'ai_chat_state.dart';

class AIChatBloc extends Bloc<AIChatEvent, AIChatState> {
  final AIAssistantRepository repository;

  AIChatBloc({required this.repository}) : super(const AIChatState()) {
    on<SendMessageEvent>(_onSendMessage);
    on<ClearChatEvent>(_onClearChat);
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<AIChatState> emit,
  ) async {
    if (event.message.trim().isEmpty) return;

    final userMessage = ChatMessageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: event.message,
      timestamp: DateTime.now(),
      isUser: true,
    );

    final updatedMessages = [...state.messages, userMessage];
    emit(state.copyWith(
      status: ChatStatus.loading,
      messages: updatedMessages,
    ));

    final result = await repository.sendMessage(event.message);

    result.fold(
      (failure) {
        final errorMessage = ChatMessageEntity(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          message: 'Xin lỗi, đã có lỗi xảy ra. Vui lòng thử lại.',
          timestamp: DateTime.now(),
          isUser: false,
        );
        emit(state.copyWith(
          status: ChatStatus.error,
          messages: [...updatedMessages, errorMessage],
          errorMessage: failure.message,
        ));
      },
      (response) {
        final botMessage = ChatMessageEntity(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          message: response.message,
          timestamp: response.timestamp,
          isUser: false,
        );
        emit(state.copyWith(
          status: ChatStatus.success,
          messages: [...updatedMessages, botMessage],
        ));
      },
    );
  }

  void _onClearChat(ClearChatEvent event, Emitter<AIChatState> emit) async {
    // Gọi API xóa server trước
    await repository.clearChatHistory();
    // Sau đó clear local
    emit(const AIChatState());
  }
}
