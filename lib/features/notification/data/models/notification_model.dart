class NotificationModel {
  final int id;
  final int userId;
  final int? senderId;
  final String title;
  final String message;
  final String? notificationType;
  final String? link;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? relatedEntityType;
  final int? relatedEntityId;

  NotificationModel({
    required this.id,
    required this.userId,
    this.senderId,
    required this.title,
    required this.message,
    this.notificationType,
    this.link,
    required this.isRead,
    required this.createdAt,
    this.readAt,
    this.relatedEntityType,
    this.relatedEntityId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as int,
      userId: json['userId'] as int,
      senderId: json['senderId'] as int?,
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      notificationType: json['notificationType'] as String?,
      link: json['link'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      readAt: json['readAt'] != null ? DateTime.parse(json['readAt'] as String) : null,
      relatedEntityType: json['relatedEntityType'] as String?,
      relatedEntityId: json['relatedEntityId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'senderId': senderId,
      'title': title,
      'message': message,
      'notificationType': notificationType,
      'link': link,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
      'relatedEntityType': relatedEntityType,
      'relatedEntityId': relatedEntityId,
    };
  }

  NotificationModel copyWith({
    int? id,
    int? userId,
    int? senderId,
    String? title,
    String? message,
    String? notificationType,
    String? link,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
    String? relatedEntityType,
    int? relatedEntityId,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      senderId: senderId ?? this.senderId,
      title: title ?? this.title,
      message: message ?? this.message,
      notificationType: notificationType ?? this.notificationType,
      link: link ?? this.link,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      relatedEntityType: relatedEntityType ?? this.relatedEntityType,
      relatedEntityId: relatedEntityId ?? this.relatedEntityId,
    );
  }
}
