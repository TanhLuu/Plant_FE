import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/admin_models.dart';
import '../models/consultation_models.dart';

class AdminRemoteDataSource {
  final ApiClient _apiClient;

  AdminRemoteDataSource(this._apiClient);

  Future<AdminDashboardModel> getStats() async {
    final response = await _apiClient.get(ApiConstants.adminStats());
    return AdminDashboardModel.fromJson(response.data['result']);
  }

  Future<List<UserModel>> getAllUsers() async {
    final response = await _apiClient.get(ApiConstants.adminUsers());
    final data = response.data['result'] as List;
    return data.map((json) => UserModel.fromJson(json)).toList();
  }

  Future<UserModel> getUserById(int id) async {
    final response = await _apiClient.get(ApiConstants.adminUserById(id));
    return UserModel.fromJson(response.data['result']);
  }

  Future<void> deleteUser(int id) async {
    await _apiClient.delete(ApiConstants.adminUserById(id));
  }

  Future<UserModel> promoteToExpert(int id) async {
    final response = await _apiClient
        .post(ApiConstants.adminPromoteToExpert(id));
    return UserModel.fromJson(response.data['result']);
  }

  Future<List<UserModel>> getAllExperts() async {
    final response = await _apiClient.get(ApiConstants.adminExperts());
    final data = response.data['result'] as List;
    return data.map((json) => UserModel.fromJson(json)).toList();
  }

  Future<List<ConsultationModel>> getAllConsultations() async {
    final response = await _apiClient.get(ApiConstants.adminConsultations());
    final data = response.data['result'] as List;
    return data.map((json) => ConsultationModel.fromJson(json)).toList();
  }

  Future<int> getPendingConsultationsCount() async {
    final response =
        await _apiClient.get(ApiConstants.adminConsultationsPendingCount());
    return response.data['result'] as int;
  }
}
