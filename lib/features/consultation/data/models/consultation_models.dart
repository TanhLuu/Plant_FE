class ConsultationModel {
  final int id;
  final int userId;
  final String userName;
  final int? expertId;
  final String? expertName;
  final int plantId;
  final String plantName;
  final String subject;
  final String description;
  final String? expertNotes;
  final String? recommendations;
  final String status;
  final String severity;
  final DateTime? resolvedAt;
  final DateTime createdAt;
  final int? ratingScore;
  final String? ratingComment;

  ConsultationModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.expertId,
    this.expertName,
    required this.plantId,
    required this.plantName,
    required this.subject,
    required this.description,
    this.expertNotes,
    this.recommendations,
    required this.status,
    required this.severity,
    this.resolvedAt,
    required this.createdAt,
    this.ratingScore,
    this.ratingComment,
  });

  factory ConsultationModel.fromJson(Map<String, dynamic> json) {
    return ConsultationModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      userName: json['userName'] ?? '',
      expertId: json['expertId'],
      expertName: json['expertName'],
      plantId: json['plantId'] ?? 0,
      plantName: json['plantName'] ?? '',
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      expertNotes: json['expertNotes'],
      recommendations: json['recommendations'],
      status: json['status'] ?? 'Pending',
      severity: json['severity'] ?? 'Mild',
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      ratingScore: json['ratingScore'],
      ratingComment: json['ratingComment'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'expertId': expertId,
      'expertName': expertName,
      'plantId': plantId,
      'plantName': plantName,
      'subject': subject,
      'description': description,
      'expertNotes': expertNotes,
      'recommendations': recommendations,
      'status': status,
      'severity': severity,
      'resolvedAt': resolvedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'ratingScore': ratingScore,
      'ratingComment': ratingComment,
    };
  }
}

class CreateConsultationModel {
  final int plantId;
  final String subject;
  final String description;
  final String severity;
  final int? expertId;

  CreateConsultationModel({
    required this.plantId,
    required this.subject,
    required this.description,
    this.severity = 'Mild',
    this.expertId,
  });

  Map<String, dynamic> toJson() {
    return {
      'plantId': plantId,
      'subject': subject,
      'description': description,
      'severity': severity,
      'expertId': expertId,
    };
  }
}
