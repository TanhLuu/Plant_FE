import 'package:equatable/equatable.dart';

class Plant extends Equatable {
  final int id;
  final int userId;
  final int? speciesId;
  final String? speciesName;
  final String plantName;
  final String? location;
  final DateTime? acquiredDate;
  final int? currentHealthScore;
  final DateTime? lastWateredAt;
  final DateTime? lastFertilizedAt;
  final DateTime? nextWateringAt;
  final String? imageUrl;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Plant({
    required this.id,
    required this.userId,
    this.speciesId,
    this.speciesName,
    required this.plantName,
    this.location,
    this.acquiredDate,
    this.currentHealthScore,
    this.lastWateredAt,
    this.lastFertilizedAt,
    this.nextWateringAt,
    this.imageUrl,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        speciesId,
        speciesName,
        plantName,
        location,
        acquiredDate,
        currentHealthScore,
        lastWateredAt,
        lastFertilizedAt,
        nextWateringAt,
        imageUrl,
        notes,
        createdAt,
        updatedAt,
      ];
}

class CreatePlantParams extends Equatable {
  final String plantName;
  final int? speciesId;
  final String? location;
  final DateTime? acquiredDate;
  final String? imageUrl;
  final String? notes;

  const CreatePlantParams({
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

class UpdatePlantParams extends Equatable {
  final String plantName;
  final int? speciesId;
  final String? location;
  final DateTime? acquiredDate;
  final String? imageUrl;
  final String? notes;

  const UpdatePlantParams({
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
