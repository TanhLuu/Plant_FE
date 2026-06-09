import '../../domain/entities/plant_entity.dart';

class PlantModel extends Plant {
  const PlantModel({
    required super.id,
    required super.userId,
    super.speciesId,
    super.speciesName,
    required super.plantName,
    super.location,
    super.acquiredDate,
    super.currentHealthScore,
    super.lastWateredAt,
    super.lastFertilizedAt,
    super.nextWateringAt,
    super.imageUrl,
    super.notes,
    required super.createdAt,
    super.updatedAt,
  });

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: json['id'] as int,
      userId: json['userId'] as int,
      speciesId: json['speciesId'] as int?,
      speciesName: json['speciesName'] as String?,
      plantName: json['plantName'] as String,
      location: json['location'] as String?,
      acquiredDate: json['acquiredDate'] != null
          ? DateTime.parse(json['acquiredDate'] as String)
          : null,
      currentHealthScore: json['currentHealthScore'] as int?,
      lastWateredAt: json['lastWateredAt'] != null
          ? DateTime.parse(json['lastWateredAt'] as String)
          : null,
      lastFertilizedAt: json['lastFertilizedAt'] != null
          ? DateTime.parse(json['lastFertilizedAt'] as String)
          : null,
      nextWateringAt: json['nextWateringAt'] != null
          ? DateTime.parse(json['nextWateringAt'] as String)
          : null,
      imageUrl: json['imageUrl'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'speciesId': speciesId,
      'speciesName': speciesName,
      'plantName': plantName,
      'location': location,
      'acquiredDate': acquiredDate?.toIso8601String(),
      'currentHealthScore': currentHealthScore,
      'lastWateredAt': lastWateredAt?.toIso8601String(),
      'lastFertilizedAt': lastFertilizedAt?.toIso8601String(),
      'nextWateringAt': nextWateringAt?.toIso8601String(),
      'imageUrl': imageUrl,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

class CreatePlantRequestModel {
  final String plantName;
  final int? speciesId;
  final String? location;
  final DateTime? acquiredDate;
  final String? imageUrl;
  final String? notes;

  const CreatePlantRequestModel({
    required this.plantName,
    this.speciesId,
    this.location,
    this.acquiredDate,
    this.imageUrl,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'plantName': plantName,
      if (speciesId != null) 'speciesId': speciesId,
      if (location != null) 'location': location,
      if (acquiredDate != null) 'acquiredDate': acquiredDate!.toIso8601String(),
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (notes != null) 'notes': notes,
    };
  }
}

class UpdatePlantRequestModel {
  final String plantName;
  final int? speciesId;
  final String? location;
  final DateTime? acquiredDate;
  final String? imageUrl;
  final String? notes;

  const UpdatePlantRequestModel({
    required this.plantName,
    this.speciesId,
    this.location,
    this.acquiredDate,
    this.imageUrl,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'plantName': plantName,
      if (speciesId != null) 'speciesId': speciesId,
      if (location != null) 'location': location,
      if (acquiredDate != null) 'acquiredDate': acquiredDate!.toIso8601String(),
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (notes != null) 'notes': notes,
    };
  }
}
