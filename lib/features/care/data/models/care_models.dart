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
      actionTypeName: json['actionTypeName'] as String,
      actionType: CareActionType.fromValue(json['actionType'] as int),
      notes: json['notes'] as String?,
      actionDate: DateTime.parse(json['actionDate'] as String),
    );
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
