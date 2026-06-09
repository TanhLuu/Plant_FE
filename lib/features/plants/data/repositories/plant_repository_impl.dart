import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/plant_entity.dart';
import '../../domain/repositories/plant_repository.dart';
import '../datasources/plant_remote_datasource.dart';
import '../models/plant_models.dart';

class PlantRepositoryImpl implements PlantRepository {
  final PlantRemoteDataSource remoteDataSource;

  PlantRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Plant>>> getMyPlants() async {
    try {
      final plants = await remoteDataSource.getMyPlants();
      return Right(plants);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Plant>> getPlantById(int id) async {
    try {
      final plant = await remoteDataSource.getPlantById(id);
      return Right(plant);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Plant>> createPlant(CreatePlantParams params) async {
    try {
      final request = CreatePlantRequestModel(
        plantName: params.plantName,
        speciesId: params.speciesId,
        location: params.location,
        acquiredDate: params.acquiredDate,
        imageUrl: params.imageUrl,
        notes: params.notes,
      );

      final plant = await remoteDataSource.createPlant(request);
      return Right(plant);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Plant>> updatePlant(int id, UpdatePlantParams params) async {
    try {
      final request = UpdatePlantRequestModel(
        plantName: params.plantName,
        speciesId: params.speciesId,
        location: params.location,
        acquiredDate: params.acquiredDate,
        imageUrl: params.imageUrl,
        notes: params.notes,
      );

      final plant = await remoteDataSource.updatePlant(id, request);
      return Right(plant);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePlant(int id) async {
    try {
      await remoteDataSource.deletePlant(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
