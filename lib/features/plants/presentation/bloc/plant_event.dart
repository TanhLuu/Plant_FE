import 'package:equatable/equatable.dart';

abstract class PlantEvent extends Equatable {
  const PlantEvent();

  @override
  List<Object?> get props => [];
}

class GetMyPlantsEvent extends PlantEvent {
  const GetMyPlantsEvent();
}

class GetPlantByIdEvent extends PlantEvent {
  final int plantId;

  const GetPlantByIdEvent(this.plantId);

  @override
  List<Object?> get props => [plantId];
}

class CreatePlantEvent extends PlantEvent {
  final String plantName;
  final int? speciesId;
  final String? location;
  final DateTime? acquiredDate;
  final String? imageUrl;
  final String? notes;

  const CreatePlantEvent({
    required this.plantName,
    this.speciesId,
    this.location,
    this.acquiredDate,
    this.imageUrl,
    this.notes,
  });

  @override
  List<Object?> get props =>
      [plantName, speciesId, location, acquiredDate, imageUrl, notes];
}

class UpdatePlantEvent extends PlantEvent {
  final int plantId;
  final String plantName;
  final int? speciesId;
  final String? location;
  final DateTime? acquiredDate;
  final String? imageUrl;
  final String? notes;

  const UpdatePlantEvent({
    required this.plantId,
    required this.plantName,
    this.speciesId,
    this.location,
    this.acquiredDate,
    this.imageUrl,
    this.notes,
  });

  @override
  List<Object?> get props =>
      [plantId, plantName, speciesId, location, acquiredDate, imageUrl, notes];
}

class DeletePlantEvent extends PlantEvent {
  final int plantId;

  const DeletePlantEvent(this.plantId);

  @override
  List<Object?> get props => [plantId];
}

class WaterPlantEvent extends PlantEvent {
  final int plantId;

  const WaterPlantEvent(this.plantId);

  @override
  List<Object?> get props => [plantId];
}

class FertilizePlantEvent extends PlantEvent {
  final int plantId;

  const FertilizePlantEvent(this.plantId);

  @override
  List<Object?> get props => [plantId];
}

class ClearPlantErrorEvent extends PlantEvent {
  const ClearPlantErrorEvent();
}
