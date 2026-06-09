import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/ai_analysis_entity.dart';
import '../../domain/repositories/ai_analysis_repository.dart';
import '../datasources/ai_analysis_remote_datasource.dart';

class AIAnalysisRepositoryImpl implements AIAnalysisRepository {
  final AIAnalysisRemoteDataSource remoteDataSource;

  AIAnalysisRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, AIAnalysis>> analyzePlant(int plantId) async {
    try {
      final analysis = await remoteDataSource.analyzePlant(plantId);
      return Right(analysis);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AIAnalysis?>> getLatestAnalysis(int plantId) async {
    try {
      final analysis = await remoteDataSource.getLatestAnalysis(plantId);
      return Right(analysis);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AIAnalysis>>> getAnalysisHistory(int plantId) async {
    try {
      final history = await remoteDataSource.getAnalysisHistory(plantId);
      return Right(history);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
