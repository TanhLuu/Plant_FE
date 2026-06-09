import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ai_analysis_entity.dart';

abstract class AIAnalysisRepository {
  Future<Either<Failure, AIAnalysis>> analyzePlant(int plantId);
  Future<Either<Failure, AIAnalysis?>> getLatestAnalysis(int plantId);
  Future<Either<Failure, List<AIAnalysis>>> getAnalysisHistory(int plantId);
}
