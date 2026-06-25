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
    on<ChatConnectionStateChanged>(_onChatConnectionStateChanged);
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
      //    Kiểm tra isClosed để tránh gọi vào bloc đã bị đóng
      _signalRService.onMessageReceived = (messageJson) {
        print("[ChatBloc] onMessageReceived callback called, isClosed=$isClosed");
        if (!isClosed) {
          add(MessageReceived(messageJson: messageJson));
        }
      };
      _signalRService.onConnectionStateChanged = (isConnected) {
        if (!isClosed) {
          add(ChatConnectionStateChanged(isConnected: isConnected));
        }
      };
      print("[ChatBloc] Callbacks registered on ChatSignalRService");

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
    emit((state as ChatConnected).copyWith(isLoadingHistory: true));
    try {
      final older = await _remoteDataSource.getChatHistory(
        event.consultationId,
        page: event.page,
        pageSize: 20,
      );
      if (state is ChatConnected) {
        final latestState = state as ChatConnected;
        final merged = [...older, ...latestState.messages];
        emit(latestState.copyWith(messages: merged, isLoadingHistory: false));
      }
    } catch (e) {
      if (state is ChatConnected) {
        emit((state as ChatConnected).copyWith(isLoadingHistory: false));
      }
    }
  }

  Future<void> _onSendChatMessage(
    SendChatMessage event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatConnected) return;
    final currentConnected = state as ChatConnected;

    // 1. OPTIMISTIC UPDATE: hiện tin nhắn ngay lập tức như Messenger
    //    Tạo tin nhắn tạm với ID âm (temp ID)
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final optimisticMessage = ChatMessageModel(
      id: tempId,
      consultationRequestId: event.consultationId,
      senderId: event.senderUserId,
      senderName: 'Bạn',
      senderAvatarUrl: null,
      content: event.content,
      attachmentUrl: event.attachmentUrl,
      createdAt: DateTime.now(),
      isRead: false,
    );
    emit(currentConnected.copyWith(
      messages: [...currentConnected.messages, optimisticMessage],
      isSending: true,
    ));

    try {
      // 2. Gửi tin nhắn thật qua SignalR
      await _signalRService.sendMessage(
        event.consultationId,
        event.content,
        attachmentUrl: event.attachmentUrl,
      );

      // 3. Reload từ REST API để thay thế tin tạm bằng tin thật (có real ID)
      final serverMessages = await _remoteDataSource.getChatHistory(
        event.consultationId,
        page: 1,
        pageSize: 30,
      );
      if (state is ChatConnected) {
        emit((state as ChatConnected).copyWith(
          messages: serverMessages,
          isSending: false,
        ));
      }
    } catch (e) {
      print("[ChatBloc] _onSendChatMessage error: $e");
      // Khi lỗi: xóa tin nhắn optimistic khỏi danh sách
      if (state is ChatConnected) {
        final withoutOptimistic = (state as ChatConnected)
            .messages
            .where((m) => m.id != tempId)
            .toList();
        emit((state as ChatConnected).copyWith(
          messages: withoutOptimistic,
          isSending: false,
        ));
      }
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
    print("[ChatBloc] _onMessageReceived event fired: ${event.messageJson}");
    if (state is! ChatConnected) {
      print("[ChatBloc] _onMessageReceived ignored: state is not ChatConnected");
      return;
    }
    final current = state as ChatConnected;
    try {
      final newMessage = ChatMessageModel.fromJson(event.messageJson);
      print("[ChatBloc] newMessage parsed: id=${newMessage.id}, content=${newMessage.content}");

      // Deduplication: bỏ qua nếu message với cùng ID đã tồn tại
      // (có thể đã được thêm qua REST reload sau khi gửi)
      if (current.messages.any((m) => m.id == newMessage.id && newMessage.id > 0)) {
        print("[ChatBloc] ReceiveMessage id=${newMessage.id} already exists, skipping duplicate");
        return;
      }

      final updatedMessages = [...current.messages, newMessage];
      emit(current.copyWith(messages: updatedMessages));
      print("[ChatBloc] emitted updated state with ${updatedMessages.length} messages");
    } catch (e, stack) {
      print("[ChatBloc] Error parsing ChatMessageModel or emitting state: $e");
      print(stack);
    }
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

  void _onChatConnectionStateChanged(
    ChatConnectionStateChanged event,
    Emitter<ChatState> emit,
  ) {
    if (state is ChatConnected) {
      emit((state as ChatConnected).copyWith(isConnected: event.isConnected));
    }
  }

  @override
  Future<void> close() async {
    await _signalRService.disconnect();
    return super.close();
  }
}
