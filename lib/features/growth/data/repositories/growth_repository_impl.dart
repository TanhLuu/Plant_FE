import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/growth_log_entity.dart';
import '../../domain/repositories/growth_repository.dart';
import '../datasources/growth_remote_datasource.dart';
import '../models/growth_models.dart';

class GrowthRepositoryImpl implements GrowthRepository {
  final GrowthRemoteDataSource remoteDataSource;

  GrowthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, GrowthLog>> logGrowth(int plantId, CreateGrowthLogParams params) async {
    try {
      final request = CreateGrowthLogRequestModel(
        heightCm: params.heightCm,
        leafCount: params.leafCount,
        notes: params.notes,
      );

      final result = await remoteDataSource.logGrowth(plantId, request);

      return Right(GrowthLog(
        id: result.id,
        plantId: result.plantId,
        heightCm: result.heightCm,
        leafCount: result.leafCount,
        notes: result.notes,
        loggedAt: result.loggedAt,
      ));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<GrowthLog>>> getGrowthHistory(int plantId) async {
    try {
      final results = await remoteDataSource.getGrowthHistory(plantId);

      final logs = results.map((model) => GrowthLog(
        id: model.id,
        plantId: model.plantId,
        heightCm: model.heightCm,
        leafCount: model.leafCount,
        notes: model.notes,
        loggedAt: model.loggedAt,
      )).toList();

      return Right(logs);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
