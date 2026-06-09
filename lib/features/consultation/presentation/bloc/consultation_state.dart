import 'package:equatable/equatable.dart';
import '../../data/models/consultation_models.dart';

abstract class ConsultationState extends Equatable {
  const ConsultationState();

  @override
  List<Object?> get props => [];
}

class ConsultationInitial extends ConsultationState {}

class ConsultationLoading extends ConsultationState {}

class ConsultationsLoaded extends ConsultationState {
  final List<ConsultationModel> consultations;

  const ConsultationsLoaded(this.consultations);

  @override
  List<Object?> get props => [consultations];
}

class ConsultationDetailLoaded extends ConsultationState {
  final ConsultationModel consultation;

  const ConsultationDetailLoaded(this.consultation);

  @override
  List<Object?> get props => [consultation];
}

class ConsultationCreated extends ConsultationState {
  final ConsultationModel consultation;

  const ConsultationCreated(this.consultation);

  @override
  List<Object?> get props => [consultation];
}

class ConsultationError extends ConsultationState {
  final String message;

  const ConsultationError(this.message);

  @override
  List<Object?> get props => [message];
}
