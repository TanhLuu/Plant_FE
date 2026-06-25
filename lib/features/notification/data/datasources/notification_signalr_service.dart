import 'package:signalr_netcore/signalr_client.dart';

typedef NotificationCallback = void Function(Map<String, dynamic> notification);
typedef ConnectionStateCallback = void Function(bool isConnected);

class NotificationSignalRService {
  HubConnection? _hubConnection;
  final String _hubUrl;

  NotificationCallback? onNotificationReceived;
  ConnectionStateCallback? onConnectionStateChanged;

  NotificationSignalRService(this._hubUrl);

  bool get isConnected =>
      _hubConnection?.state == HubConnectionState.Connected;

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

    _hubConnection!.on('ReceiveNotification', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        final raw = arguments[0];
        if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);
          onNotificationReceived?.call(map);
        }
      }
    });

    await _hubConnection!.start();
    onConnectionStateChanged?.call(true);
  }

  Future<void> disconnect() async {
    onNotificationReceived = null;
    onConnectionStateChanged = null;
    if (_hubConnection != null) {
      await _hubConnection!.stop();
      _hubConnection = null;
    }
  }
}
