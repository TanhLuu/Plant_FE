import 'package:equatable/equatable.dart';

class GrowthLog extends Equatable {
  final int id;
  final int plantId;
  final double? heightCm;
  final int? leafCount;
  final String? notes;
  final DateTime loggedAt;

  const GrowthLog({
    required this.id,
    required this.plantId,
    this.heightCm,
    this.leafCount,
    this.notes,
    required this.loggedAt,
  });

  @override
  List<Object?> get props => [id, plantId, heightCm, leafCount, notes, loggedAt];
}

class CreateGrowthLogParams extends Equatable {
  final double? heightCm;
  final int? leafCount;
  final String? notes;

  const CreateGrowthLogParams({
    this.heightCm,
    this.leafCount,
    this.notes,
  });

  @override
  List<Object?> get props => [heightCm, leafCount, notes];
}
