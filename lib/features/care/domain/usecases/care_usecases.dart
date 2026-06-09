import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/care_log_entity.dart';
import '../../domain/enums/care_action_type.dart';
import '../../domain/repositories/care_repository.dart';

class WaterPlantUseCase {
  final CareRepository repository;

  WaterPlantUseCase(this.repository);

  Future<Either<Failure, CareLog>> call(int plantId) {
    return repository.logCareAction(
      plantId,
      CreateCareLogParams(actionType: CareActionType.watered),
    );
  }
}

class FertilizePlantUseCase {
  final CareRepository repository;

  FertilizePlantUseCase(this.repository);

  Future<Either<Failure, CareLog>> call(int plantId) {
    return repository.logCareAction(
      plantId,
      CreateCareLogParams(actionType: CareActionType.fertilized),
    );
  }
}

class GetCareHistoryUseCase {
  final CareRepository repository;

  GetCareHistoryUseCase(this.repository);

  Future<Either<Failure, List<CareLog>>> call(int plantId) {
    return repository.getCareHistory(plantId);
  }
}
