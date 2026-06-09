import '../../domain/entities/symptom_entity.dart';

class SymptomModel extends Symptom {
  const SymptomModel({
    required super.id,
    required super.symptomName,
    super.description,
  });

  factory SymptomModel.fromJson(Map<String, dynamic> json) {
    return SymptomModel(
      id: json['id'] as int,
      symptomName: json['symptomName'] as String,
      description: json['description'] as String?,
    );
  }
}

class PlantSymptomModel extends PlantSymptom {
  const PlantSymptomModel({
    required super.id,
    required super.plantId,
    required super.symptomId,
    super.symptomName,
    super.severityLevel,
    super.notes,
    required super.recordedAt,
  });

  factory PlantSymptomModel.fromJson(Map<String, dynamic> json) {
    return PlantSymptomModel(
      id: json['id'] as int,
      plantId: json['plantId'] as int,
      symptomId: json['symptomId'] as int,
      symptomName: json['symptomName'] as String?,
      severityLevel: json['severityLevel'] != null
          ? SeverityLevel.values[(json['severityLevel'] as int).clamp(0, SeverityLevel.values.length - 1)]
          : null,
      notes: json['notes'] as String?,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
    );
  }
}

class RecordSymptomRequestModel {
  final int symptomId;
  final int? severityLevel;
  final String? notes;

  const RecordSymptomRequestModel({
    required this.symptomId,
    this.severityLevel,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'symptomId': symptomId,
      if (severityLevel != null) 'severityLevel': severityLevel,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }
}
