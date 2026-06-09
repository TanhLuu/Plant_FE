import 'package:equatable/equatable.dart';
import '../../domain/entities/plant_entity.dart';

enum PlantStatus {
  initial,
  loading,
  success,
  error,
  creating,
  created,
  updating,
  updated,
  deleting,
  deleted,
  watering,
  watered,
  fertilizing,
  fertilized,
}

class PlantState extends Equatable {
  final PlantStatus status;
  final List<Plant> plants;
  final Plant? selectedPlant;
  final String? errorMessage;
  final bool isLoading;

  const PlantState({
    this.status = PlantStatus.initial,
    this.plants = const [],
    this.selectedPlant,
    this.errorMessage,
    this.isLoading = false,
  });

  PlantState copyWith({
    PlantStatus? status,
    List<Plant>? plants,
    Plant? selectedPlant,
    String? errorMessage,
    bool? isLoading,
  }) {
    return PlantState(
      status: status ?? this.status,
      plants: plants ?? this.plants,
      selectedPlant: selectedPlant ?? this.selectedPlant,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props =>
      [status, plants, selectedPlant, errorMessage, isLoading];
}
