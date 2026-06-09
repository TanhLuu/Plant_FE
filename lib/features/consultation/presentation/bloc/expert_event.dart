import 'package:equatable/equatable.dart';

abstract class ExpertEvent extends Equatable {
  const ExpertEvent();

  @override
  List<Object?> get props => [];
}

class LoadPendingConsultations extends ExpertEvent {}

class LoadExpertConsultations extends ExpertEvent {}

class LoadConsultation extends ExpertEvent {
  final int consultationId;

  const LoadConsultation(this.consultationId);

  @override
  List<Object?> get props => [consultationId];
}

class AssignConsultation extends ExpertEvent {
  final int consultationId;

  const AssignConsultation(this.consultationId);

  @override
  List<Object?> get props => [consultationId];
}

class RespondToConsultation extends ExpertEvent {
  final int consultationId;
  final String expertNotes;
  final String recommendations;

  const RespondToConsultation({
    required this.consultationId,
    required this.expertNotes,
    required this.recommendations,
  });

  @override
  List<Object?> get props => [consultationId, expertNotes, recommendations];
}

class LoadPendingCount extends ExpertEvent {}
