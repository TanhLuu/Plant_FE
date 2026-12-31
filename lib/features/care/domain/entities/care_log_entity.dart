import 'package:equatable/equatable.dart';
import '../enums/care_action_type.dart';

class CareLog extends Equatable {
  final int id;
  final int plantId;
  final String actionTypeName;
  final CareActionType actionType;
  final String? notes;
  final DateTime actionDate;

  const CareLog({
    required this.id,
    required this.plantId,
    required this.actionTypeName,
    required this.actionType,
    this.notes,
    required this.actionDate,
  });

  @override
  List<Object?> get props =>
      [id, plantId, actionTypeName, actionType, notes, actionDate];
}

class CreateCareLogParams extends Equatable {
  final CareActionType actionType;
  final String? notes;
  final DateTime? actionDate;

  const CreateCareLogParams({
    required this.actionType,
    this.notes,
    this.actionDate,
  });

  @override
  List<Object?> get props => [actionType, notes, actionDate];
}
