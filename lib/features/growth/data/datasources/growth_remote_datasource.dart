import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/growth_models.dart';

abstract class GrowthRemoteDataSource {
  Future<GrowthLogModel> logGrowth(int plantId, CreateGrowthLogRequestModel request);
  Future<List<GrowthLogModel>> getGrowthHistory(int plantId);
}

class GrowthRemoteDataSourceImpl implements GrowthRemoteDataSource {
  final ApiClient apiClient;

  GrowthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<GrowthLogModel> logGrowth(int plantId, CreateGrowthLogRequestModel request) async {
    try {
      final response = await apiClient.post(
        ApiConstants.growthLog(plantId),
        data: request.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return GrowthLogModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Failed to log growth');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<GrowthLogModel>> getGrowthHistory(int plantId) async {
    try {
      final response = await apiClient.get(ApiConstants.growthLog(plantId));

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> logsJson = data['data'] as List<dynamic>;
        return logsJson
            .map((json) => GrowthLogModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw ServerException(message: data['message'] ?? 'Failed to get growth history');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
