import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/datasources/chat_signalr_service.dart';
import '../../data/models/chat_models.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRemoteDataSource _remoteDataSource;
  final ChatSignalRService _signalRService;

  ChatBloc({
    required ChatRemoteDataSource remoteDataSource,
    required ChatSignalRService signalRService,
  })  : _remoteDataSource = remoteDataSource,
        _signalRService = signalRService,
        super(ChatInitial()) {
    on<InitChatConnection>(_onInitChatConnection);
    on<LoadChatHistory>(_onLoadChatHistory);
    on<SendChatMessage>(_onSendChatMessage);
    on<MarkChatAsRead>(_onMarkChatAsRead);
    on<MessageReceived>(_onMessageReceived);
    on<DisconnectChat>(_onDisconnectChat);
    on<RateExpert>(_onRateExpert);
  }

  Future<void> _onInitChatConnection(
    InitChatConnection event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatConnecting());
    try {
      // 1. Load lịch sử tin nhắn từ REST API trước
      final history = await _remoteDataSource.getChatHistory(
        event.consultationId,
        page: 1,
        pageSize: 30,
      );

      emit(ChatConnected(messages: history, isLoadingHistory: false));

      // 2. Đăng ký callback nhận tin nhắn mới
      _signalRService.onMessageReceived = (messageJson) {
        add(MessageReceived(messageJson: messageJson));
      };
      _signalRService.onConnectionStateChanged = (isConnected) {
        if (state is ChatConnected) {
          emit((state as ChatConnected).copyWith(isConnected: isConnected));
        }
      };

      // 3. Kết nối SignalR và tham gia phòng chat
      await _signalRService.connect(event.token);
      await _signalRService.joinConsultation(event.consultationId);

      // 4. Đánh dấu đã đọc ngay khi vào phòng
      await _remoteDataSource.markAsRead(event.consultationId);

      if (state is ChatConnected) {
        emit((state as ChatConnected).copyWith(isConnected: true));
      }
    } catch (e) {
      emit(ChatError('Không thể kết nối: ${e.toString()}'));
    }
  }

  Future<void> _onLoadChatHistory(
    LoadChatHistory event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatConnected) return;
    final current = state as ChatConnected;
    emit(current.copyWith(isLoadingHistory: true));
    try {
      final older = await _remoteDataSource.getChatHistory(
        event.consultationId,
        page: event.page,
        pageSize: 20,
      );
      // Prepend old messages at the beginning
      final merged = [...older, ...current.messages];
      emit(current.copyWith(messages: merged, isLoadingHistory: false));
    } catch (e) {
      emit(current.copyWith(isLoadingHistory: false));
    }
  }

  Future<void> _onSendChatMessage(
    SendChatMessage event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatConnected) return;
    final current = state as ChatConnected;
    emit(current.copyWith(isSending: true));
    try {
      await _signalRService.sendMessage(
        event.consultationId,
        event.content,
        attachmentUrl: event.attachmentUrl,
      );
      // Server broadcasts the message back via ReceiveMessage event
      emit(current.copyWith(isSending: false));
    } catch (e) {
      emit(current.copyWith(isSending: false));
    }
  }

  Future<void> _onMarkChatAsRead(
    MarkChatAsRead event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _remoteDataSource.markAsRead(event.consultationId);
    } catch (_) {}
  }

  void _onMessageReceived(
    MessageReceived event,
    Emitter<ChatState> emit,
  ) {
    if (state is! ChatConnected) return;
    final current = state as ChatConnected;
    final newMessage = ChatMessageModel.fromJson(event.messageJson);
    emit(current.copyWith(messages: [...current.messages, newMessage]));
  }

  Future<void> _onDisconnectChat(
    DisconnectChat event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _signalRService.leaveConsultation(event.consultationId);
      await _signalRService.disconnect();
    } catch (_) {}
  }

  Future<void> _onRateExpert(
    RateExpert event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _remoteDataSource.rateExpert(
        consultationId: event.consultationId,
        ratingScore: event.ratingScore,
        comment: event.comment,
      );
      emit(ChatRatingSuccess());
    } catch (e) {
      emit(ChatRatingError(e.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _signalRService.disconnect();
    return super.close();
  }
}
