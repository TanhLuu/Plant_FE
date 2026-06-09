import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/care_log_entity.dart';
import '../../domain/repositories/care_repository.dart';
import '../datasources/care_remote_datasource.dart';
import '../models/care_models.dart';

class CareRepositoryImpl implements CareRepository {
  final CareRemoteDataSource remoteDataSource;

  CareRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, CareLog>> logCareAction(int plantId, CreateCareLogParams params) async {
    try {
      final request = CreateCareLogRequestModel(
        actionType: params.actionType.value,
        notes: params.notes,
        actionDate: params.actionDate,
      );

      final careLog = await remoteDataSource.logCareAction(plantId, request);
      return Right(careLog);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CareLog>>> getCareHistory(int plantId) async {
    try {
      final logs = await remoteDataSource.getCareHistory(plantId);
      return Right(logs);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
