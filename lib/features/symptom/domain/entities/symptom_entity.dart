import 'package:equatable/equatable.dart';

enum SeverityLevel { mild, moderate, severe }

class Symptom extends Equatable {
  final int id;
  final String symptomName;
  final String? description;

  const Symptom({
    required this.id,
    required this.symptomName,
    this.description,
  });

  @override
  List<Object?> get props => [id, symptomName, description];
}

class PlantSymptom extends Equatable {
  final int id;
  final int plantId;
  final int symptomId;
  final String? symptomName;
  final SeverityLevel? severityLevel;
  final String? notes;
  final DateTime recordedAt;

  const PlantSymptom({
    required this.id,
    required this.plantId,
    required this.symptomId,
    this.symptomName,
    this.severityLevel,
    this.notes,
    required this.recordedAt,
  });

  @override
  List<Object?> get props => [id, plantId, symptomId, symptomName, severityLevel, notes, recordedAt];
}
