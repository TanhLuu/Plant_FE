import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ai_analysis_entity.dart';
import '../repositories/ai_analysis_repository.dart';

class AnalyzePlantUseCase {
  final AIAnalysisRepository _repository;

  AnalyzePlantUseCase(this._repository);

  Future<Either<Failure, AIAnalysis>> call(int plantId) {
    return _repository.analyzePlant(plantId);
  }
}

class GetLatestAnalysisUseCase {
  final AIAnalysisRepository _repository;

  GetLatestAnalysisUseCase(this._repository);

  Future<Either<Failure, AIAnalysis?>> call(int plantId) {
    return _repository.getLatestAnalysis(plantId);
  }
}

class GetAnalysisHistoryUseCase {
  final AIAnalysisRepository _repository;

  GetAnalysisHistoryUseCase(this._repository);

  Future<Either<Failure, List<AIAnalysis>>> call(int plantId) {
    return _repository.getAnalysisHistory(plantId);
  }
}
