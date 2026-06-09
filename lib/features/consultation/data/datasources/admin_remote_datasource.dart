import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../models/admin_models.dart';
import '../../consultation/data/models/consultation_models.dart';

class AdminRemoteDataSource {
  final DioClient _dioClient;

  AdminRemoteDataSource(this._dioClient);

  Future<AdminDashboardModel> getStats() async {
    final response = await _dioClient.get(ApiConstants.adminStats());
    return AdminDashboardModel.fromJson(response.data['result']);
  }

  Future<List<UserModel>> getAllUsers() async {
    final response = await _dioClient.get(ApiConstants.adminUsers());
    final data = response.data['result'] as List;
    return data.map((json) => UserModel.fromJson(json)).toList();
  }

  Future<UserModel> getUserById(int id) async {
    final response = await _dioClient.get(ApiConstants.adminUserById(id));
    return UserModel.fromJson(response.data['result']);
  }

  Future<void> deleteUser(int id) async {
    await _dioClient.delete(ApiConstants.adminUserById(id));
  }

  Future<UserModel> promoteToExpert(int id) async {
    final response = await _dioClient
        .post(ApiConstants.adminPromoteToExpert(id));
    return UserModel.fromJson(response.data['result']);
  }

  Future<List<UserModel>> getAllExperts() async {
    final response = await _dioClient.get(ApiConstants.adminExperts());
    final data = response.data['result'] as List;
    return data.map((json) => UserModel.fromJson(json)).toList();
  }

  Future<List<ConsultationModel>> getAllConsultations() async {
    final response = await _dioClient.get(ApiConstants.adminConsultations());
    final data = response.data['result'] as List;
    return data.map((json) => ConsultationModel.fromJson(json)).toList();
  }

  Future<int> getPendingConsultationsCount() async {
    final response =
        await _dioClient.get(ApiConstants.adminConsultationsPendingCount());
    return response.data['result'] as int;
  }
}
