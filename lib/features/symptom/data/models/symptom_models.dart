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
    SeverityLevel? severity;
    if (json['severityLevel'] != null) {
      final value = json['severityLevel'];
      if (value is int) {
        severity = SeverityLevel.values[value.clamp(0, SeverityLevel.values.length - 1)];
      } else if (value is String) {
        final str = value.toLowerCase();
        if (str.contains('mild') || str == '0') {
          severity = SeverityLevel.mild;
        } else if (str.contains('moderate') || str == '1') {
          severity = SeverityLevel.moderate;
        } else if (str.contains('severe') || str == '2') {
          severity = SeverityLevel.severe;
        }
      }
    }
    return PlantSymptomModel(
      id: json['id'] as int,
      plantId: json['plantId'] as int,
      symptomId: json['symptomId'] as int,
      symptomName: json['symptomName'] as String?,
      severityLevel: severity,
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
