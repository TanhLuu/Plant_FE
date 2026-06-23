import '../../../../core/network/api_client.dart';
import '../models/chat_models.dart';

class ExpertProfileRemoteDataSource {
  final ApiClient _apiClient;

  ExpertProfileRemoteDataSource(this._apiClient);

  // GET /api/experts — Danh sách tất cả chuyên gia
  Future<List<ExpertProfileModel>> getAllExperts() async {
    final response = await _apiClient.get('/api/experts');
    final data = response.data['data'] as List;
    return data.map((json) => ExpertProfileModel.fromJson(json)).toList();
  }

  // GET /api/experts/{id}/profile — Hồ sơ chi tiết
  Future<ExpertProfileModel> getExpertProfile(int expertUserId) async {
    final response = await _apiClient.get('/api/experts/$expertUserId/profile');
    return ExpertProfileModel.fromJson(response.data['data']);
  }

  // GET /api/experts/{id}/ratings — Danh sách đánh giá
  Future<List<ExpertRatingModel>> getExpertRatings(int expertUserId) async {
    final response = await _apiClient.get('/api/experts/$expertUserId/ratings');
    final data = response.data['data'] as List;
    return data.map((json) => ExpertRatingModel.fromJson(json)).toList();
  }
}
