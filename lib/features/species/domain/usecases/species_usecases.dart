import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/species_entity.dart';
import '../repositories/species_repository.dart';

class GetAllSpeciesUseCase {
  final SpeciesRepository repository;

  GetAllSpeciesUseCase(this.repository);

  Future<Either<Failure, List<Species>>> call() {
    return repository.getAllSpecies();
  }
}

class GetSpeciesByIdUseCase {
  final SpeciesRepository repository;

  GetSpeciesByIdUseCase(this.repository);

  Future<Either<Failure, Species>> call(int id) {
    return repository.getSpeciesById(id);
  }
}
