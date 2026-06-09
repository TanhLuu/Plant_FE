import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/ai_analysis_repository.dart';
import 'ai_analysis_event.dart';
import 'ai_analysis_state.dart';

class AIAnalysisBloc extends Bloc<AIAnalysisEvent, AIAnalysisState> {
  final AIAnalysisRepository repository;

  AIAnalysisBloc({required this.repository}) : super(const AIAnalysisState()) {
    on<AnalyzePlantEvent>(_onAnalyzePlant);
    on<GetLatestAnalysisEvent>(_onGetLatestAnalysis);
    on<GetAnalysisHistoryEvent>(_onGetAnalysisHistory);
    on<ClearAnalysisEvent>(_onClearAnalysis);
  }

  Future<void> _onAnalyzePlant(
    AnalyzePlantEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    emit(state.copyWith(status: AIAnalysisStatus.loading));

    final result = await repository.analyzePlant(event.plantId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: AIAnalysisStatus.error,
        errorMessage: failure.message,
      )),
      (analysis) => emit(state.copyWith(
        status: AIAnalysisStatus.success,
        latestAnalysis: analysis,
      )),
    );
  }

  Future<void> _onGetLatestAnalysis(
    GetLatestAnalysisEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    emit(state.copyWith(status: AIAnalysisStatus.loading));

    final result = await repository.getLatestAnalysis(event.plantId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: AIAnalysisStatus.error,
        errorMessage: failure.message,
      )),
      (analysis) => emit(state.copyWith(
        status: AIAnalysisStatus.success,
        latestAnalysis: analysis,
      )),
    );
  }

  Future<void> _onGetAnalysisHistory(
    GetAnalysisHistoryEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    emit(state.copyWith(status: AIAnalysisStatus.loading));

    final result = await repository.getAnalysisHistory(event.plantId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: AIAnalysisStatus.error,
        errorMessage: failure.message,
      )),
      (history) => emit(state.copyWith(
        status: AIAnalysisStatus.success,
        analysisHistory: history,
      )),
    );
  }

  void _onClearAnalysis(
    ClearAnalysisEvent event,
    Emitter<AIAnalysisState> emit,
  ) {
    emit(const AIAnalysisState());
  }
}
