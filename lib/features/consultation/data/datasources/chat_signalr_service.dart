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
    print("[SignalR] Connecting to $_hubUrl");
    // Chỉ dừng connection cũ, KHÔNG xóa callbacks
    if (_hubConnection != null) {
      await _stopConnection();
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
      print("[SignalR] Connection closed with error: $error");
      onConnectionStateChanged?.call(false);
    });

    _hubConnection!.onreconnecting(({error}) {
      print("[SignalR] Connection reconnecting: $error");
      onConnectionStateChanged?.call(false);
    });

    _hubConnection!.onreconnected(({connectionId}) {
      print("[SignalR] Connection reconnected with connectionId: $connectionId");
      onConnectionStateChanged?.call(true);
    });

    // Lắng nghe sự kiện "ReceiveMessage" từ server broadcast
    _hubConnection!.on('ReceiveMessage', (arguments) {
      print("[SignalR] ReceiveMessage event triggered! arguments: $arguments");
      if (arguments != null && arguments.isNotEmpty) {
        final raw = arguments[0];
        print("[SignalR] raw type: ${raw.runtimeType}, raw value: $raw");
        if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);
          onMessageReceived?.call(map);
        } else {
          print("[SignalR] ReceiveMessage ignored: raw is not a Map!");
        }
      } else {
        print("[SignalR] ReceiveMessage ignored: arguments list is empty or null!");
      }
    });

    try {
      await _hubConnection!.start();
      print("[SignalR] Connection successfully started! State: ${_hubConnection!.state}");
      onConnectionStateChanged?.call(true);
    } catch (e) {
      print("[SignalR] Connection start failed: $e");
      rethrow;
    }
  }

  /// Tham gia vào phòng chat của phiên tư vấn
  Future<void> joinConsultation(int consultationId) async {
    if (!isConnected) {
      print("[SignalR] Cannot JoinConsultation: not connected!");
      return;
    }
    print("[SignalR] Invoking JoinConsultation for $consultationId");
    try {
      await _hubConnection!
          .invoke('JoinConsultation', args: [consultationId]);
      print("[SignalR] JoinConsultation invoked successfully");
    } catch (e) {
      print("[SignalR] JoinConsultation invoke failed: $e");
      rethrow;
    }
  }

  /// Rời phòng chat của phiên tư vấn
  Future<void> leaveConsultation(int consultationId) async {
    if (!isConnected) return;
    print("[SignalR] Invoking LeaveConsultation for $consultationId");
    await _hubConnection!
        .invoke('LeaveConsultation', args: [consultationId]);
  }

  /// Gửi tin nhắn văn bản (và tuỳ chọn URL đính kèm)
  Future<void> sendMessage(
      int consultationId, String content, {String? attachmentUrl}) async {
    if (!isConnected) {
      print("[SignalR] Cannot SendMessage: not connected!");
      throw Exception('Chưa kết nối đến server chat. Vui lòng thử lại.');
    }
    print("[SignalR] Invoking SendMessage for $consultationId: $content");
    try {
      await _hubConnection!.invoke('SendMessage', args: [
        consultationId,
        {
          'content': content,
          'attachmentUrl': attachmentUrl,
        }
      ]);
      print("[SignalR] SendMessage invoked successfully");
    } catch (e) {
      print("[SignalR] SendMessage invoke failed: $e");
      rethrow;
    }
  }

  /// Chỉ dừng kết nối WS, KHÔNG xóa callbacks
  /// Dùng nội bộ khi reconnect để giữ callbacks
  Future<void> _stopConnection() async {
    if (_hubConnection != null) {
      await _hubConnection!.stop();
      _hubConnection = null;
    }
  }

  /// Ngắt kết nối và giải phóng tài nguyên hoàn toàn (xóa callbacks)
  /// Chỉ gọi khi thoát khỏi chat page
  Future<void> disconnect() async {
    onMessageReceived = null;
    onConnectionStateChanged = null;
    await _stopConnection();
  }
}
