import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/species_entity.dart';

abstract class SpeciesRepository {
  Future<Either<Failure, List<Species>>> getAllSpecies();
  Future<Either<Failure, Species>> getSpeciesById(int id);
}
