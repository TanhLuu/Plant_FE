import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/plant_entity.dart';
import '../../domain/usecases/plant_usecases.dart';
import '../../../care/domain/usecases/care_usecases.dart';
import 'plant_event.dart';
import 'plant_state.dart';

class PlantBloc extends Bloc<PlantEvent, PlantState> {
  final GetMyPlantsUseCase getMyPlantsUseCase;
  final GetPlantByIdUseCase getPlantByIdUseCase;
  final CreatePlantUseCase createPlantUseCase;
  final UpdatePlantUseCase updatePlantUseCase;
  final DeletePlantUseCase deletePlantUseCase;
  final WaterPlantUseCase waterPlantUseCase;
  final FertilizePlantUseCase fertilizePlantUseCase;

  PlantBloc({
    required this.getMyPlantsUseCase,
    required this.getPlantByIdUseCase,
    required this.createPlantUseCase,
    required this.updatePlantUseCase,
    required this.deletePlantUseCase,
    required this.waterPlantUseCase,
    required this.fertilizePlantUseCase,
  }) : super(const PlantState()) {
    on<GetMyPlantsEvent>(_onGetMyPlants);
    on<GetPlantByIdEvent>(_onGetPlantById);
    on<CreatePlantEvent>(_onCreatePlant);
    on<UpdatePlantEvent>(_onUpdatePlant);
    on<DeletePlantEvent>(_onDeletePlant);
    on<WaterPlantEvent>(_onWaterPlant);
    on<FertilizePlantEvent>(_onFertilizePlant);
    on<ClearPlantErrorEvent>(_onClearError);
  }

  Future<void> _onGetMyPlants(
    GetMyPlantsEvent event,
    Emitter<PlantState> emit,
  ) async {
    emit(state.copyWith(status: PlantStatus.loading, isLoading: true));

    final result = await getMyPlantsUseCase();

    result.fold(
      (failure) => emit(state.copyWith(
        status: PlantStatus.error,
        errorMessage: failure.message,
        isLoading: false,
      )),
      (plants) => emit(state.copyWith(
        status: PlantStatus.success,
        plants: plants,
        isLoading: false,
      )),
    );
  }

  Future<void> _onGetPlantById(
    GetPlantByIdEvent event,
    Emitter<PlantState> emit,
  ) async {
    emit(state.copyWith(status: PlantStatus.loading, isLoading: true));

    final result = await getPlantByIdUseCase(event.plantId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: PlantStatus.error,
        errorMessage: failure.message,
        isLoading: false,
      )),
      (plant) => emit(state.copyWith(
        status: PlantStatus.success,
        selectedPlant: plant,
        isLoading: false,
      )),
    );
  }

  Future<void> _onCreatePlant(
    CreatePlantEvent event,
    Emitter<PlantState> emit,
  ) async {
    emit(state.copyWith(status: PlantStatus.creating, isLoading: true));

    final params = CreatePlantParams(
      plantName: event.plantName,
      speciesId: event.speciesId,
      location: event.location,
      acquiredDate: event.acquiredDate,
      imageUrl: event.imageUrl,
      notes: event.notes,
    );

    final result = await createPlantUseCase(params);

    result.fold(
      (failure) => emit(state.copyWith(
        status: PlantStatus.error,
        errorMessage: failure.message,
        isLoading: false,
      )),
      (plant) {
        final updatedPlants = [...state.plants, plant];
        emit(state.copyWith(
          status: PlantStatus.created,
          plants: updatedPlants,
          selectedPlant: plant,
          isLoading: false,
        ));
      },
    );
  }

  Future<void> _onUpdatePlant(
    UpdatePlantEvent event,
    Emitter<PlantState> emit,
  ) async {
    emit(state.copyWith(status: PlantStatus.updating, isLoading: true));

    final params = UpdatePlantParams(
      plantName: event.plantName,
      speciesId: event.speciesId,
      location: event.location,
      acquiredDate: event.acquiredDate,
      imageUrl: event.imageUrl,
      notes: event.notes,
    );

    final result = await updatePlantUseCase(event.plantId, params);

    result.fold(
      (failure) => emit(state.copyWith(
        status: PlantStatus.error,
        errorMessage: failure.message,
        isLoading: false,
      )),
      (plant) {
        final updatedPlants = state.plants.map((p) {
          return p.id == plant.id ? plant : p;
        }).toList();
        emit(state.copyWith(
          status: PlantStatus.updated,
          plants: updatedPlants,
          selectedPlant: plant,
          isLoading: false,
        ));
      },
    );
  }

  Future<void> _onDeletePlant(
    DeletePlantEvent event,
    Emitter<PlantState> emit,
  ) async {
    // Find the plant to delete (from list or selectedPlant)
    Plant? plantToDelete;
    if (state.plants.isNotEmpty) {
      try {
        plantToDelete = state.plants.firstWhere((p) => p.id == event.plantId);
      } catch (_) {
        plantToDelete = state.selectedPlant;
      }
    } else {
      plantToDelete = state.selectedPlant;
    }

    final updatedPlants = state.plants.where((p) => p.id != event.plantId).toList();
    emit(state.copyWith(
      status: PlantStatus.deleting,
      plants: updatedPlants,
      isLoading: true,
    ));

    final result = await deletePlantUseCase(event.plantId);

    result.fold(
      (failure) {
        if (plantToDelete != null) {
          final restoredPlants = [...updatedPlants, plantToDelete];
          emit(state.copyWith(
            status: PlantStatus.error,
            errorMessage: failure.message,
            plants: restoredPlants,
            isLoading: false,
          ));
        } else {
          emit(state.copyWith(
            status: PlantStatus.error,
            errorMessage: failure.message,
            isLoading: false,
          ));
        }
      },
      (_) => emit(state.copyWith(
        status: PlantStatus.deleted,
        plants: updatedPlants,
        selectedPlant: null,
        isLoading: false,
      )),
    );
  }

  Future<void> _onWaterPlant(
    WaterPlantEvent event,
    Emitter<PlantState> emit,
  ) async {
    emit(state.copyWith(status: PlantStatus.watering));

    final result = await waterPlantUseCase(event.plantId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: PlantStatus.error,
        errorMessage: failure.message,
      )),
      (careLog) {
        final updatedSelectedPlant = state.selectedPlant != null &&
            state.selectedPlant!.id == event.plantId
            ? Plant(
                id: state.selectedPlant!.id,
                userId: state.selectedPlant!.userId,
                speciesId: state.selectedPlant!.speciesId,
                speciesName: state.selectedPlant!.speciesName,
                plantName: state.selectedPlant!.plantName,
                location: state.selectedPlant!.location,
                acquiredDate: state.selectedPlant!.acquiredDate,
                currentHealthScore: state.selectedPlant!.currentHealthScore,
                lastWateredAt: careLog.actionDate,
                lastFertilizedAt: state.selectedPlant!.lastFertilizedAt,
                nextWateringAt: state.selectedPlant!.nextWateringAt,
                imageUrl: state.selectedPlant!.imageUrl,
                notes: state.selectedPlant!.notes,
                createdAt: state.selectedPlant!.createdAt,
                updatedAt: state.selectedPlant!.updatedAt,
              )
            : state.selectedPlant;

        final updatedPlants = state.plants.map((p) {
          if (p.id == event.plantId) {
            return Plant(
              id: p.id,
              userId: p.userId,
              speciesId: p.speciesId,
              speciesName: p.speciesName,
              plantName: p.plantName,
              location: p.location,
              acquiredDate: p.acquiredDate,
              currentHealthScore: p.currentHealthScore,
              lastWateredAt: careLog.actionDate,
              lastFertilizedAt: p.lastFertilizedAt,
              nextWateringAt: p.nextWateringAt,
              imageUrl: p.imageUrl,
              notes: p.notes,
              createdAt: p.createdAt,
              updatedAt: p.updatedAt,
            );
          }
          return p;
        }).toList();

        emit(state.copyWith(
          status: PlantStatus.watered,
          plants: updatedPlants,
          selectedPlant: updatedSelectedPlant,
        ));
      },
    );
  }

  Future<void> _onFertilizePlant(
    FertilizePlantEvent event,
    Emitter<PlantState> emit,
  ) async {
    emit(state.copyWith(status: PlantStatus.fertilizing));

    final result = await fertilizePlantUseCase(event.plantId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: PlantStatus.error,
        errorMessage: failure.message,
      )),
      (careLog) {
        final updatedSelectedPlant = state.selectedPlant != null &&
            state.selectedPlant!.id == event.plantId
            ? Plant(
                id: state.selectedPlant!.id,
                userId: state.selectedPlant!.userId,
                speciesId: state.selectedPlant!.speciesId,
                speciesName: state.selectedPlant!.speciesName,
                plantName: state.selectedPlant!.plantName,
                location: state.selectedPlant!.location,
                acquiredDate: state.selectedPlant!.acquiredDate,
                currentHealthScore: state.selectedPlant!.currentHealthScore,
                lastWateredAt: state.selectedPlant!.lastWateredAt,
                lastFertilizedAt: careLog.actionDate,
                nextWateringAt: state.selectedPlant!.nextWateringAt,
                imageUrl: state.selectedPlant!.imageUrl,
                notes: state.selectedPlant!.notes,
                createdAt: state.selectedPlant!.createdAt,
                updatedAt: state.selectedPlant!.updatedAt,
              )
            : state.selectedPlant;

        final updatedPlants = state.plants.map((p) {
          if (p.id == event.plantId) {
            return Plant(
              id: p.id,
              userId: p.userId,
              speciesId: p.speciesId,
              speciesName: p.speciesName,
              plantName: p.plantName,
              location: p.location,
              acquiredDate: p.acquiredDate,
              currentHealthScore: p.currentHealthScore,
              lastWateredAt: p.lastWateredAt,
              lastFertilizedAt: careLog.actionDate,
              nextWateringAt: p.nextWateringAt,
              imageUrl: p.imageUrl,
              notes: p.notes,
              createdAt: p.createdAt,
              updatedAt: p.updatedAt,
            );
          }
          return p;
        }).toList();

        emit(state.copyWith(
          status: PlantStatus.fertilized,
          plants: updatedPlants,
          selectedPlant: updatedSelectedPlant,
        ));
      },
    );
  }

  void _onClearError(
    ClearPlantErrorEvent event,
    Emitter<PlantState> emit,
  ) {
    emit(state.copyWith(
      status: PlantStatus.initial,
      errorMessage: null,
    ));
  }
}
