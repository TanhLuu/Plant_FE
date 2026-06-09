import 'package:equatable/equatable.dart';
import '../../data/models/consultation_models.dart';

abstract class ConsultationEvent extends Equatable {
  const ConsultationEvent();

  @override
  List<Object?> get props => [];
}

class LoadMyConsultations extends ConsultationEvent {}

class LoadConsultationDetail extends ConsultationEvent {
  final int consultationId;

  const LoadConsultationDetail(this.consultationId);

  @override
  List<Object?> get props => [consultationId];
}

class CreateConsultation extends ConsultationEvent {
  final CreateConsultationModel request;

  const CreateConsultation(this.request);

  @override
  List<Object?> get props => [request];
}
