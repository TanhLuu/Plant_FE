import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/symptom_entity.dart';

abstract class SymptomRepository {
  Future<Either<Failure, List<Symptom>>> getAllSymptoms();
  Future<Either<Failure, PlantSymptom>> recordSymptom(int plantId, int symptomId, SeverityLevel? severityLevel, String? notes);
  Future<Either<Failure, PlantSymptom>> updateSymptomRecord(int plantId, int symptomRecordId, int symptomId, SeverityLevel? severityLevel, String? notes);
  Future<Either<Failure, void>> deleteSymptomRecord(int plantId, int symptomRecordId);
  Future<Either<Failure, List<PlantSymptom>>> getPlantSymptoms(int plantId);
}
