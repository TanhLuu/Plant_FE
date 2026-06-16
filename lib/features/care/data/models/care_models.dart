import '../../domain/entities/care_log_entity.dart';
import '../../domain/enums/care_action_type.dart';

class CareLogModel extends CareLog {
  const CareLogModel({
    required super.id,
    required super.plantId,
    required super.actionTypeName,
    required super.actionType,
    super.notes,
    required super.actionDate,
  });

  factory CareLogModel.fromJson(Map<String, dynamic> json) {
    return CareLogModel(
      id: json['id'] as int,
      plantId: json['plantId'] as int,
      actionTypeName: (json['actionType'] is String)
          ? json['actionType'] as String
          : _actionTypeToName(json['actionType'] as int),
      actionType: (json['actionType'] is String)
          ? CareActionType.fromName(json['actionType'] as String)
          : CareActionType.fromValue(json['actionType'] as int),
      notes: json['notes'] as String?,
      actionDate: DateTime.parse(json['actionDate'] as String),
    );
  }

  static String _actionTypeToName(int actionType) {
    switch (actionType) {
      case 1: return 'Watering';
      case 2: return 'Fertilizing';
      case 3: return 'Pruning';
      default: return 'Unknown';
    }
  }
}

class CreateCareLogRequestModel {
  final int actionType;
  final String? notes;
  final DateTime? actionDate;

  const CreateCareLogRequestModel({
    required this.actionType,
    this.notes,
    this.actionDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'actionType': actionType,
      if (notes != null) 'notes': notes,
      if (actionDate != null) 'actionDate': actionDate!.toIso8601String(),
    };
  }
}
