import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/symptom_entity.dart';
import '../../domain/repositories/symptom_repository.dart';
import '../datasources/symptom_remote_datasource.dart';
import '../models/symptom_models.dart';

class SymptomRepositoryImpl implements SymptomRepository {
  final SymptomRemoteDataSource remoteDataSource;

  SymptomRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Symptom>>> getAllSymptoms() async {
    try {
      final symptoms = await remoteDataSource.getAllSymptoms();
      return Right(symptoms);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PlantSymptom>> recordSymptom(
    int plantId,
    int symptomId,
    SeverityLevel? severityLevel,
    String? notes,
  ) async {
    try {
      final request = RecordSymptomRequestModel(
        symptomId: symptomId,
        severityLevel: severityLevel?.index,
        notes: notes,
      );
      final result = await remoteDataSource.recordSymptom(plantId, request);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PlantSymptom>> updateSymptomRecord(
    int plantId,
    int symptomRecordId,
    int symptomId,
    SeverityLevel? severityLevel,
    String? notes,
  ) async {
    try {
      final request = RecordSymptomRequestModel(
        symptomId: symptomId,
        severityLevel: severityLevel?.index,
        notes: notes,
      );
      final result = await remoteDataSource.updateSymptomRecord(plantId, symptomRecordId, request);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSymptomRecord(int plantId, int symptomRecordId) async {
    try {
      await remoteDataSource.deleteSymptomRecord(plantId, symptomRecordId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PlantSymptom>>> getPlantSymptoms(int plantId) async {
    try {
      final symptoms = await remoteDataSource.getPlantSymptoms(plantId);
      return Right(symptoms);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
