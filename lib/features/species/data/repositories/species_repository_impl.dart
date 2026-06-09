import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/species_entity.dart';
import '../../domain/repositories/species_repository.dart';
import '../datasources/species_remote_datasource.dart';

class SpeciesRepositoryImpl implements SpeciesRepository {
  final SpeciesRemoteDataSource remoteDataSource;

  SpeciesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Species>>> getAllSpecies() async {
    try {
      final species = await remoteDataSource.getAllSpecies();
      return Right(species);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Species>> getSpeciesById(int id) async {
    try {
      final species = await remoteDataSource.getSpeciesById(id);
      return Right(species);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
