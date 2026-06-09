import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../models/consultation_models.dart';

class ExpertRemoteDataSource {
  final DioClient _dioClient;

  ExpertRemoteDataSource(this._dioClient);

  Future<List<ConsultationModel>> getPendingConsultations() async {
    final response =
        await _dioClient.get(ApiConstants.expertConsultationsPending());
    final data = response.data['result'] as List;
    return data.map((json) => ConsultationModel.fromJson(json)).toList();
  }

  Future<List<ConsultationModel>> getMyConsultations() async {
    final response =
        await _dioClient.get(ApiConstants.expertConsultations());
    final data = response.data['result'] as List;
    return data.map((json) => ConsultationModel.fromJson(json)).toList();
  }

  Future<ConsultationModel> getConsultationById(int id) async {
    final response =
        await _dioClient.get(ApiConstants.expertConsultationById(id));
    return ConsultationModel.fromJson(response.data['result']);
  }

  Future<ConsultationModel> assignConsultation(int id) async {
    final response = await _dioClient
        .post(ApiConstants.expertAssignConsultation(id));
    return ConsultationModel.fromJson(response.data['result']);
  }

  Future<ConsultationModel> respondToConsultation(
      int id, String expertNotes, String recommendations) async {
    final response = await _dioClient.post(
      ApiConstants.expertRespondConsultation(id),
      data: {
        'expertNotes': expertNotes,
        'recommendations': recommendations,
      },
    );
    return ConsultationModel.fromJson(response.data['result']);
  }

  Future<int> getPendingCount() async {
    final response = await _dioClient
        .get(ApiConstants.expertConsultationsPendingCount());
    return response.data['result'] as int;
  }
}
