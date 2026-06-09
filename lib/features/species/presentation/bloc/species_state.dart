import 'package:equatable/equatable.dart';
import '../../domain/entities/species_entity.dart';

enum SpeciesStatus {
  initial,
  loading,
  success,
  error,
}

class SpeciesState extends Equatable {
  final SpeciesStatus status;
  final List<Species> speciesList;
  final Species? selectedSpecies;
  final String? errorMessage;
  final bool isLoading;

  const SpeciesState({
    this.status = SpeciesStatus.initial,
    this.speciesList = const [],
    this.selectedSpecies,
    this.errorMessage,
    this.isLoading = false,
  });

  SpeciesState copyWith({
    SpeciesStatus? status,
    List<Species>? speciesList,
    Species? selectedSpecies,
    String? errorMessage,
    bool? isLoading,
  }) {
    return SpeciesState(
      status: status ?? this.status,
      speciesList: speciesList ?? this.speciesList,
      selectedSpecies: selectedSpecies ?? this.selectedSpecies,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [status, speciesList, selectedSpecies, errorMessage, isLoading];
}
