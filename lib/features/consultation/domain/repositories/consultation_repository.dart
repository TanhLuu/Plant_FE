import '../../data/models/consultation_models.dart';

abstract class ConsultationRepository {
  Future<List<ConsultationModel>> getMyConsultations();
  Future<ConsultationModel> getConsultationById(int id);
  Future<ConsultationModel> createConsultation(CreateConsultationModel request);
  Future<ConsultationModel> getOrCreateActiveConsultation(int expertId);
}
