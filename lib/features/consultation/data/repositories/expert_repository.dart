import '../../consultation/data/models/consultation_models.dart';
import '../datasources/expert_remote_datasource.dart';

class ExpertRepository {
  final ExpertRemoteDataSource _remoteDataSource;

  ExpertRepository(this._remoteDataSource);

  Future<List<ConsultationModel>> getPendingConsultations() async {
    return await _remoteDataSource.getPendingConsultations();
  }

  Future<List<ConsultationModel>> getMyConsultations() async {
    return await _remoteDataSource.getMyConsultations();
  }

  Future<ConsultationModel> getConsultationById(int id) async {
    return await _remoteDataSource.getConsultationById(id);
  }

  Future<ConsultationModel> assignConsultation(int id) async {
    return await _remoteDataSource.assignConsultation(id);
  }

  Future<ConsultationModel> respondToConsultation(
      int id, String expertNotes, String recommendations) async {
    return await _remoteDataSource.respondToConsultation(
        id, expertNotes, recommendations);
  }

  Future<int> getPendingCount() async {
    return await _remoteDataSource.getPendingCount();
  }
}
