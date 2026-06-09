class ChatMessage {
  final String id;
  final String message;
  final DateTime timestamp;
  final bool isUser;

  const ChatMessage({
    required this.id,
    required this.message,
    required this.timestamp,
    required this.isUser,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, {required bool isUser}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: (json['message'] as String?) ?? (json['Message'] as String?) ?? '',
      timestamp: _parseTimestamp(json['timestamp'] ?? json['Timestamp']),
      isUser: isUser,
    );
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'isUser': isUser,
    };
  }
}
