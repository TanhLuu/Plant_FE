import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/species_usecases.dart';
import 'species_event.dart';
import 'species_state.dart';

class SpeciesBloc extends Bloc<SpeciesEvent, SpeciesState> {
  final GetAllSpeciesUseCase getAllSpeciesUseCase;
  final GetSpeciesByIdUseCase getSpeciesByIdUseCase;

  SpeciesBloc({
    required this.getAllSpeciesUseCase,
    required this.getSpeciesByIdUseCase,
  }) : super(const SpeciesState()) {
    on<GetAllSpeciesEvent>(_onGetAllSpecies);
    on<GetSpeciesByIdEvent>(_onGetSpeciesById);
  }

  Future<void> _onGetAllSpecies(
    GetAllSpeciesEvent event,
    Emitter<SpeciesState> emit,
  ) async {
    emit(state.copyWith(status: SpeciesStatus.loading, isLoading: true));

    final result = await getAllSpeciesUseCase();

    result.fold(
      (failure) => emit(state.copyWith(
        status: SpeciesStatus.error,
        errorMessage: failure.message,
        isLoading: false,
      )),
      (species) => emit(state.copyWith(
        status: SpeciesStatus.success,
        speciesList: species,
        isLoading: false,
      )),
    );
  }

  Future<void> _onGetSpeciesById(
    GetSpeciesByIdEvent event,
    Emitter<SpeciesState> emit,
  ) async {
    emit(state.copyWith(status: SpeciesStatus.loading, isLoading: true));

    final result = await getSpeciesByIdUseCase(event.speciesId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: SpeciesStatus.error,
        errorMessage: failure.message,
        isLoading: false,
      )),
      (species) => emit(state.copyWith(
        status: SpeciesStatus.success,
        selectedSpecies: species,
        isLoading: false,
      )),
    );
  }
}
