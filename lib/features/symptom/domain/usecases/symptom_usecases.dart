import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/symptom_entity.dart';
import '../../domain/repositories/symptom_repository.dart';

class GetAllSymptomsUseCase {
  final SymptomRepository repository;

  GetAllSymptomsUseCase(this.repository);

  Future<Either<Failure, List<Symptom>>> call() {
    return repository.getAllSymptoms();
  }
}

class RecordSymptomUseCase {
  final SymptomRepository repository;

  RecordSymptomUseCase(this.repository);

  Future<Either<Failure, PlantSymptom>> call({
    required int plantId,
    required int symptomId,
    SeverityLevel? severityLevel,
    String? notes,
  }) {
    return repository.recordSymptom(plantId, symptomId, severityLevel, notes);
  }
}

class GetPlantSymptomsUseCase {
  final SymptomRepository repository;

  GetPlantSymptomsUseCase(this.repository);

  Future<Either<Failure, List<PlantSymptom>>> call(int plantId) {
    return repository.getPlantSymptoms(plantId);
  }
}

class UpdateSymptomRecordUseCase {
  final SymptomRepository repository;

  UpdateSymptomRecordUseCase(this.repository);

  Future<Either<Failure, PlantSymptom>> call({
    required int plantId,
    required int symptomRecordId,
    required int symptomId,
    SeverityLevel? severityLevel,
    String? notes,
  }) {
    return repository.updateSymptomRecord(plantId, symptomRecordId, symptomId, severityLevel, notes);
  }
}

class DeleteSymptomRecordUseCase {
  final SymptomRepository repository;

  DeleteSymptomRecordUseCase(this.repository);

  Future<Either<Failure, void>> call({required int plantId, required int symptomRecordId}) {
    return repository.deleteSymptomRecord(plantId, symptomRecordId);
  }
}
