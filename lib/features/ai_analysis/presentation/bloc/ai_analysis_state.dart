import '../../domain/entities/ai_analysis_entity.dart';

enum AIAnalysisStatus { initial, loading, success, error }

class AIAnalysisState {
  final AIAnalysisStatus status;
  final AIAnalysis? latestAnalysis;
  final List<AIAnalysis> analysisHistory;
  final String? errorMessage;

  const AIAnalysisState({
    this.status = AIAnalysisStatus.initial,
    this.latestAnalysis,
    this.analysisHistory = const [],
    this.errorMessage,
  });

  AIAnalysisState copyWith({
    AIAnalysisStatus? status,
    AIAnalysis? latestAnalysis,
    List<AIAnalysis>? analysisHistory,
    String? errorMessage,
  }) {
    return AIAnalysisState(
      status: status ?? this.status,
      latestAnalysis: latestAnalysis ?? this.latestAnalysis,
      analysisHistory: analysisHistory ?? this.analysisHistory,
      errorMessage: errorMessage,
    );
  }
}
