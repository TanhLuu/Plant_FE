abstract class AIAnalysisEvent {}

class AnalyzePlantEvent extends AIAnalysisEvent {
  final int plantId;

  AnalyzePlantEvent(this.plantId);
}

class GetLatestAnalysisEvent extends AIAnalysisEvent {
  final int plantId;

  GetLatestAnalysisEvent(this.plantId);
}

class GetAnalysisHistoryEvent extends AIAnalysisEvent {
  final int plantId;

  GetAnalysisHistoryEvent(this.plantId);
}

class ClearAnalysisEvent extends AIAnalysisEvent {}
