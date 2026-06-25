class ChatMessageModel {
  final int id;
  final int consultationRequestId;
  final int senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final String? content;
  final String? attachmentUrl;
  final DateTime createdAt;
  final bool isRead;

  ChatMessageModel({
    required this.id,
    required this.consultationRequestId,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    this.content,
    this.attachmentUrl,
    required this.createdAt,
    required this.isRead,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] ?? json['Id'] ?? 0,
      consultationRequestId: json['consultationRequestId'] ?? json['ConsultationRequestId'] ?? 0,
      senderId: json['senderId'] ?? json['SenderId'] ?? 0,
      senderName: json['senderName'] ?? json['SenderName'] ?? 'Unknown',
      senderAvatarUrl: json['senderAvatarUrl'] ?? json['SenderAvatarUrl'],
      content: json['content'] ?? json['Content'],
      attachmentUrl: json['attachmentUrl'] ?? json['AttachmentUrl'],
      createdAt: (json['createdAt'] ?? json['CreatedAt']) != null
          ? DateTime.parse(json['createdAt'] ?? json['CreatedAt'])
          : DateTime.now(),
      isRead: json['isRead'] ?? json['IsRead'] ?? false,
    );
  }
}

class ExpertProfileModel {
  final int id;
  final int userId;
  final String name;
  final String? avatarUrl;
  final String? description;
  final String? specialization;
  final double averageRating;
  final int ratingCount;

  ExpertProfileModel({
    required this.id,
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.description,
    this.specialization,
    this.averageRating = 0.0,
    this.ratingCount = 0,
  });

  factory ExpertProfileModel.fromJson(Map<String, dynamic> json) {
    return ExpertProfileModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      name: json['fullName'] ?? json['name'] ?? 'Chuyên gia',
      avatarUrl: json['avatarUrl'],
      description: json['description'],
      specialization: json['specialization'],
      averageRating: (json['averageRating'] ?? 0.0).toDouble(),
      ratingCount: json['ratingCount'] ?? 0,
    );
  }
}

class ExpertRatingModel {
  final int id;
  final int consultationRequestId;
  final int userId;
  final int expertId;
  final int ratingScore;
  final String? comment;
  final DateTime createdAt;

  ExpertRatingModel({
    required this.id,
    required this.consultationRequestId,
    required this.userId,
    required this.expertId,
    required this.ratingScore,
    this.comment,
    required this.createdAt,
  });

  factory ExpertRatingModel.fromJson(Map<String, dynamic> json) {
    return ExpertRatingModel(
      id: json['id'] ?? 0,
      consultationRequestId: json['consultationRequestId'] ?? 0,
      userId: json['userId'] ?? 0,
      expertId: json['expertId'] ?? 0,
      ratingScore: json['ratingScore'] ?? 0,
      comment: json['comment'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
