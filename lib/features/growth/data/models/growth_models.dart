class GrowthLogModel {
  final int id;
  final int plantId;
  final double? heightCm;
  final int? leafCount;
  final String? notes;
  final DateTime loggedAt;

  const GrowthLogModel({
    required this.id,
    required this.plantId,
    this.heightCm,
    this.leafCount,
    this.notes,
    required this.loggedAt,
  });

  factory GrowthLogModel.fromJson(Map<String, dynamic> json) {
    return GrowthLogModel(
      id: json['id'] as int,
      plantId: json['plantId'] as int,
      heightCm: json['heightCm'] != null 
          ? (json['heightCm'] as num).toDouble() 
          : null,
      leafCount: json['leafCount'] as int?,
      notes: json['notes'] as String?,
      loggedAt: DateTime.parse(json['loggedAt'] as String),
    );
  }
}

class CreateGrowthLogRequestModel {
  final double? heightCm;
  final int? leafCount;
  final String? notes;

  const CreateGrowthLogRequestModel({
    this.heightCm,
    this.leafCount,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      if (heightCm != null) 'heightCm': heightCm,
      if (leafCount != null) 'leafCount': leafCount,
      if (notes != null) 'notes': notes,
    };
  }
}
