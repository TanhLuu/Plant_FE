import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/expert_repository.dart';
import 'expert_event.dart';
import 'expert_state.dart';

class ExpertBloc extends Bloc<ExpertEvent, ExpertState> {
  final ExpertRepository _repository;

  ExpertBloc(this._repository) : super(ExpertInitial()) {
    on<LoadPendingConsultations>(_onLoadPendingConsultations);
    on<LoadExpertConsultations>(_onLoadExpertConsultations);
    on<LoadConsultation>(_onLoadConsultation);
    on<AssignConsultation>(_onAssignConsultation);
    on<RespondToConsultation>(_onRespondToConsultation);
    on<LoadPendingCount>(_onLoadPendingCount);
  }

  Future<void> _onLoadPendingConsultations(
    LoadPendingConsultations event,
    Emitter<ExpertState> emit,
  ) async {
    emit(ExpertLoading());
    try {
      final consultations = await _repository.getPendingConsultations();
      emit(ExpertConsultationsLoaded(consultations));
    } catch (e) {
      emit(ExpertError(e.toString()));
    }
  }

  Future<void> _onLoadExpertConsultations(
    LoadExpertConsultations event,
    Emitter<ExpertState> emit,
  ) async {
    emit(ExpertLoading());
    try {
      final consultations = await _repository.getMyConsultations();
      emit(ExpertConsultationsLoaded(consultations));
    } catch (e) {
      emit(ExpertError(e.toString()));
    }
  }

  Future<void> _onLoadConsultation(
    LoadConsultation event,
    Emitter<ExpertState> emit,
  ) async {
    emit(ExpertLoading());
    try {
      final consultation = await _repository.getConsultationById(event.consultationId);
      emit(ExpertConsultationDetailLoaded(consultation));
    } catch (e) {
      emit(ExpertError(e.toString()));
    }
  }

  Future<void> _onAssignConsultation(
    AssignConsultation event,
    Emitter<ExpertState> emit,
  ) async {
    emit(ExpertLoading());
    try {
      final consultation = await _repository.assignConsultation(event.consultationId);
      emit(ExpertConsultationAssigned(consultation));
    } catch (e) {
      emit(ExpertError(e.toString()));
    }
  }

  Future<void> _onRespondToConsultation(
    RespondToConsultation event,
    Emitter<ExpertState> emit,
  ) async {
    emit(ExpertLoading());
    try {
      final consultation = await _repository.respondToConsultation(
        event.consultationId,
        event.expertNotes,
        event.recommendations,
      );
      emit(ExpertConsultationResponded(consultation));
    } catch (e) {
      emit(ExpertError(e.toString()));
    }
  }

  Future<void> _onLoadPendingCount(
    LoadPendingCount event,
    Emitter<ExpertState> emit,
  ) async {
    try {
      final count = await _repository.getPendingCount();
      emit(ExpertPendingCountLoaded(count));
    } catch (e) {
      emit(ExpertError(e.toString()));
    }
  }
}
