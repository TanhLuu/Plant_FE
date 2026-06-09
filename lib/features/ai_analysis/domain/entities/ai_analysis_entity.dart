class AIAnalysis {
  final int id;
  final int plantId;
  final String? plantName;
  final String? insight;
  final String? recommendation;
  final int? healthScore;
  final String? aiModel;
  final int? tokenUsed;
  final String? analysisType;
  final DateTime createdAt;

  const AIAnalysis({
    required this.id,
    required this.plantId,
    this.plantName,
    this.insight,
    this.recommendation,
    this.healthScore,
    this.aiModel,
    this.tokenUsed,
    this.analysisType,
    required this.createdAt,
  });
}
