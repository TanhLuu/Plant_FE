import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/plant_entity.dart';
import '../../domain/repositories/plant_repository.dart';

class GetMyPlantsUseCase {
  final PlantRepository repository;

  GetMyPlantsUseCase(this.repository);

  Future<Either<Failure, List<Plant>>> call() {
    return repository.getMyPlants();
  }
}

class GetPlantByIdUseCase {
  final PlantRepository repository;

  GetPlantByIdUseCase(this.repository);

  Future<Either<Failure, Plant>> call(int id) {
    return repository.getPlantById(id);
  }
}

class CreatePlantUseCase {
  final PlantRepository repository;

  CreatePlantUseCase(this.repository);

  Future<Either<Failure, Plant>> call(CreatePlantParams params) {
    return repository.createPlant(params);
  }
}

class UpdatePlantUseCase {
  final PlantRepository repository;

  UpdatePlantUseCase(this.repository);

  Future<Either<Failure, Plant>> call(int id, UpdatePlantParams params) {
    return repository.updatePlant(id, params);
  }
}

class DeletePlantUseCase {
  final PlantRepository repository;

  DeletePlantUseCase(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.deletePlant(id);
  }
}
