import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/plant_entity.dart';

abstract class PlantRepository {
  Future<Either<Failure, List<Plant>>> getMyPlants();
  Future<Either<Failure, Plant>> getPlantById(int id);
  Future<Either<Failure, Plant>> createPlant(CreatePlantParams params);
  Future<Either<Failure, Plant>> updatePlant(int id, UpdatePlantParams params);
  Future<Either<Failure, void>> deletePlant(int id);
}
