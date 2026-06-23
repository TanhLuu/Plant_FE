import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/consultation_models.dart';

class ConsultationRemoteDataSource {
  final ApiClient _apiClient;

  ConsultationRemoteDataSource(this._apiClient);

  Future<List<ConsultationModel>> getMyConsultations() async {
    final response = await _apiClient.get(ApiConstants.consultations);
    final data = response.data['data'] as List;
    return data.map((json) => ConsultationModel.fromJson(json)).toList();
  }

  Future<ConsultationModel> getConsultationById(int id) async {
    final response = await _apiClient.get(ApiConstants.consultationById(id));
    return ConsultationModel.fromJson(response.data['data']);
  }

  Future<ConsultationModel> createConsultation(
      CreateConsultationModel request) async {
    final response = await _apiClient.post(
      ApiConstants.consultations,
      data: request.toJson(),
    );
    return ConsultationModel.fromJson(response.data['data']);
  }

  Future<ConsultationModel> getOrCreateActiveConsultation(int expertId) async {
    final response = await _apiClient.get('${ApiConstants.consultations}/active-or-create/$expertId');
    return ConsultationModel.fromJson(response.data['data']);
  }
}
