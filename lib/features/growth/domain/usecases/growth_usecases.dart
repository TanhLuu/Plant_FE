import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/growth_log_entity.dart';
import '../../domain/repositories/growth_repository.dart';

class LogGrowthUseCase {
  final GrowthRepository repository;

  LogGrowthUseCase(this.repository);

  Future<Either<Failure, GrowthLog>> call(int plantId, CreateGrowthLogParams params) {
    return repository.logGrowth(plantId, params);
  }
}

class GetGrowthHistoryUseCase {
  final GrowthRepository repository;

  GetGrowthHistoryUseCase(this.repository);

  Future<Either<Failure, List<GrowthLog>>> call(int plantId) {
    return repository.getGrowthHistory(plantId);
  }
}
