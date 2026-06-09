import '../../domain/entities/ai_analysis_entity.dart';

class AIAnalysisModel extends AIAnalysis {
  const AIAnalysisModel({
    required super.id,
    required super.plantId,
    super.plantName,
    super.insight,
    super.recommendation,
    super.healthScore,
    super.aiModel,
    super.tokenUsed,
    super.analysisType,
    required super.createdAt,
  });

  factory AIAnalysisModel.fromJson(Map<String, dynamic> json) {
    return AIAnalysisModel(
      id: json['id'] as int,
      plantId: json['plantId'] as int,
      plantName: json['plantName'] as String?,
      insight: json['insight'] as String?,
      recommendation: json['recommendation'] as String?,
      healthScore: json['healthScore'] as int?,
      aiModel: json['aiModel'] as String?,
      tokenUsed: json['tokenUsed'] as int?,
      analysisType: json['analysisType'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plantId': plantId,
      'plantName': plantName,
      'insight': insight,
      'recommendation': recommendation,
      'healthScore': healthScore,
      'aiModel': aiModel,
      'tokenUsed': tokenUsed,
      'analysisType': analysisType,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
