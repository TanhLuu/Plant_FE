import '../../data/datasources/consultation_remote_datasource.dart';
import '../../domain/repositories/consultation_repository.dart';
import '../models/consultation_models.dart';

class ConsultationRepositoryImpl implements ConsultationRepository {
  final ConsultationRemoteDataSource _remoteDataSource;

  ConsultationRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<ConsultationModel>> getMyConsultations() async {
    return await _remoteDataSource.getMyConsultations();
  }

  @override
  Future<ConsultationModel> getConsultationById(int id) async {
    return await _remoteDataSource.getConsultationById(id);
  }

  @override
  Future<ConsultationModel> createConsultation(
      CreateConsultationModel request) async {
    return await _remoteDataSource.createConsultation(request);
  }

  @override
  Future<ConsultationModel> getOrCreateActiveConsultation(int expertId) async {
    return await _remoteDataSource.getOrCreateActiveConsultation(expertId);
  }
}
