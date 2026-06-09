import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../models/consultation_models.dart';

class ConsultationRemoteDataSource {
  final DioClient _dioClient;

  ConsultationRemoteDataSource(this._dioClient);

  Future<List<ConsultationModel>> getMyConsultations() async {
    final response = await _dioClient.get(ApiConstants.consultation);
    final data = response.data['result'] as List;
    return data.map((json) => ConsultationModel.fromJson(json)).toList();
  }

  Future<ConsultationModel> getConsultationById(int id) async {
    final response = await _dioClient.get('${ApiConstants.consultation}/$id');
    return ConsultationModel.fromJson(response.data['result']);
  }

  Future<ConsultationModel> createConsultation(
      CreateConsultationModel request) async {
    final response = await _dioClient.post(
      ApiConstants.consultation,
      data: request.toJson(),
    );
    return ConsultationModel.fromJson(response.data['result']);
  }
}
