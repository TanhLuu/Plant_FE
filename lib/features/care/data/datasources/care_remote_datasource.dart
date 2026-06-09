import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/care_models.dart';

abstract class CareRemoteDataSource {
  Future<CareLogModel> logCareAction(int plantId, CreateCareLogRequestModel request);
  Future<List<CareLogModel>> getCareHistory(int plantId);
}

class CareRemoteDataSourceImpl implements CareRemoteDataSource {
  final ApiClient apiClient;

  CareRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<CareLogModel> logCareAction(int plantId, CreateCareLogRequestModel request) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.care}/plant/$plantId/log',
        data: request.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return CareLogModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Failed to log care action');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<CareLogModel>> getCareHistory(int plantId) async {
    try {
      final response = await apiClient.get('${ApiConstants.care}/plant/$plantId/history');

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> logsJson = data['data'] as List<dynamic>;
        return logsJson
            .map((json) => CareLogModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw ServerException(message: data['message'] ?? 'Failed to get care history');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
