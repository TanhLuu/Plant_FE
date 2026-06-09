import 'package:equatable/equatable.dart';
import '../../data/models/consultation_models.dart';

abstract class ExpertState extends Equatable {
  const ExpertState();

  @override
  List<Object?> get props => [];
}

class ExpertInitial extends ExpertState {}

class ExpertLoading extends ExpertState {}

class ExpertConsultationsLoaded extends ExpertState {
  final List<ConsultationModel> consultations;

  const ExpertConsultationsLoaded(this.consultations);

  @override
  List<Object?> get props => [consultations];
}

class ExpertConsultationDetailLoaded extends ExpertState {
  final ConsultationModel consultation;

  const ExpertConsultationDetailLoaded(this.consultation);

  @override
  List<Object?> get props => [consultation];
}

class ExpertConsultationAssigned extends ExpertState {
  final ConsultationModel consultation;

  const ExpertConsultationAssigned(this.consultation);

  @override
  List<Object?> get props => [consultation];
}

class ExpertConsultationResponded extends ExpertState {
  final ConsultationModel consultation;

  const ExpertConsultationResponded(this.consultation);

  @override
  List<Object?> get props => [consultation];
}

class ExpertPendingCountLoaded extends ExpertState {
  final int count;

  const ExpertPendingCountLoaded(this.count);

  @override
  List<Object?> get props => [count];
}

class ExpertError extends ExpertState {
  final String message;

  const ExpertError(this.message);

  @override
  List<Object?> get props => [message];
}
