import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/consultation_repository.dart';
import 'consultation_event.dart';
import 'consultation_state.dart';

class ConsultationBloc extends Bloc<ConsultationEvent, ConsultationState> {
  final ConsultationRepository _repository;

  ConsultationBloc(this._repository) : super(ConsultationInitial()) {
    on<LoadMyConsultations>(_onLoadMyConsultations);
    on<LoadConsultationDetail>(_onLoadConsultationDetail);
    on<CreateConsultation>(_onCreateConsultation);
  }

  Future<void> _onLoadMyConsultations(
    LoadMyConsultations event,
    Emitter<ConsultationState> emit,
  ) async {
    emit(ConsultationLoading());
    try {
      final consultations = await _repository.getMyConsultations();
      emit(ConsultationsLoaded(consultations));
    } catch (e) {
      emit(ConsultationError(e.toString()));
    }
  }

  Future<void> _onLoadConsultationDetail(
    LoadConsultationDetail event,
    Emitter<ConsultationState> emit,
  ) async {
    emit(ConsultationLoading());
    try {
      final consultation =
          await _repository.getConsultationById(event.consultationId);
      emit(ConsultationDetailLoaded(consultation));
    } catch (e) {
      emit(ConsultationError(e.toString()));
    }
  }

  Future<void> _onCreateConsultation(
    CreateConsultation event,
    Emitter<ConsultationState> emit,
  ) async {
    emit(ConsultationLoading());
    try {
      final consultation = await _repository.createConsultation(event.request);
      emit(ConsultationCreated(consultation));
    } catch (e) {
      emit(ConsultationError(e.toString()));
    }
  }
}
