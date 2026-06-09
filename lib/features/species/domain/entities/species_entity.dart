import 'package:equatable/equatable.dart';

class Species extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? careInstructions;
  final String? wateringFrequency;
  final String? sunlightRequirement;
  final String? origin;

  const Species({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.careInstructions,
    this.wateringFrequency,
    this.sunlightRequirement,
    this.origin,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        imageUrl,
        careInstructions,
        wateringFrequency,
        sunlightRequirement,
        origin,
      ];
}
