import 'package:signalr_netcore/signalr_client.dart';

typedef MessageCallback = void Function(Map<String, dynamic> message);
typedef ConnectionStateCallback = void Function(bool isConnected);

class ChatSignalRService {
  HubConnection? _hubConnection;
  final String _hubUrl;

  MessageCallback? onMessageReceived;
  ConnectionStateCallback? onConnectionStateChanged;

  ChatSignalRService(this._hubUrl);

  bool get isConnected =>
      _hubConnection?.state == HubConnectionState.Connected;

  /// Khởi tạo và kết nối đến SignalR Hub với token xác thực
  Future<void> connect(String token) async {
    if (_hubConnection != null) {
      await disconnect();
    }

    final httpOptions = HttpConnectionOptions(
      accessTokenFactory: () async => token,
      logMessageContent: false,
    );

    _hubConnection = HubConnectionBuilder()
        .withUrl(_hubUrl, options: httpOptions)
        .withAutomaticReconnect(retryDelays: [0, 2000, 5000, 10000])
        .build();

    _hubConnection!.onclose(({error}) {
      onConnectionStateChanged?.call(false);
    });

    _hubConnection!.onreconnecting(({error}) {
      onConnectionStateChanged?.call(false);
    });

    _hubConnection!.onreconnected(({connectionId}) {
      onConnectionStateChanged?.call(true);
    });

    // Lắng nghe sự kiện "ReceiveMessage" từ server broadcast
    _hubConnection!.on('ReceiveMessage', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        final raw = arguments[0];
        if (raw is Map<String, dynamic>) {
          onMessageReceived?.call(raw);
        }
      }
    });

    await _hubConnection!.start();
    onConnectionStateChanged?.call(true);
  }

  /// Tham gia vào phòng chat của phiên tư vấn
  Future<void> joinConsultation(int consultationId) async {
    if (!isConnected) return;
    await _hubConnection!
        .invoke('JoinConsultation', args: [consultationId]);
  }

  /// Rời phòng chat của phiên tư vấn
  Future<void> leaveConsultation(int consultationId) async {
    if (!isConnected) return;
    await _hubConnection!
        .invoke('LeaveConsultation', args: [consultationId]);
  }

  /// Gửi tin nhắn văn bản (và tuỳ chọn URL đính kèm)
  Future<void> sendMessage(
      int consultationId, String content, {String? attachmentUrl}) async {
    if (!isConnected) {
      throw Exception('Chưa kết nối đến server chat. Vui lòng thử lại.');
    }

    await _hubConnection!.invoke('SendMessage', args: [
      consultationId,
      {
        'content': content,
        'attachmentUrl': attachmentUrl,
      }
    ]);
  }

  /// Ngắt kết nối và giải phóng tài nguyên
  Future<void> disconnect() async {
    onMessageReceived = null;
    onConnectionStateChanged = null;
    if (_hubConnection != null) {
      await _hubConnection!.stop();
      _hubConnection = null;
    }
  }
}
