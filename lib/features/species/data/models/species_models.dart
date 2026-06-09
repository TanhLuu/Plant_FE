import '../../domain/entities/species_entity.dart';

class SpeciesModel extends Species {
  const SpeciesModel({
    required super.id,
    required super.name,
    super.description,
    super.imageUrl,
    super.careInstructions,
    super.wateringFrequency,
    super.sunlightRequirement,
    super.origin,
  });

  factory SpeciesModel.fromJson(Map<String, dynamic> json) {
    return SpeciesModel(
      id: json['id'] as int,
      name: (json['speciesName'] ?? json['SpeciesName'] ?? json['name']) as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String? ?? json['ImageUrl'] as String?,
      careInstructions: json['careInstructions'] as String? ?? json['CareInstructions'] as String?,
      wateringFrequency: json['wateringFrequency'] as String? ?? 
          json['recommendedWaterIntervalDays']?.toString() ??
          json['RecommendedWaterIntervalDays']?.toString(),
      sunlightRequirement: json['sunlightRequirement'] as String? ?? json['RecommendedLightLevel'] as String?,
      origin: json['origin'] as String? ?? json['ScientificName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'careInstructions': careInstructions,
      'wateringFrequency': wateringFrequency,
      'sunlightRequirement': sunlightRequirement,
      'origin': origin,
    };
  }
}
