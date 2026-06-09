import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/ai_analysis_model.dart';

abstract class AIAnalysisRemoteDataSource {
  Future<AIAnalysisModel> analyzePlant(int plantId);
  Future<AIAnalysisModel?> getLatestAnalysis(int plantId);
  Future<List<AIAnalysisModel>> getAnalysisHistory(int plantId);
}

class AIAnalysisRemoteDataSourceImpl implements AIAnalysisRemoteDataSource {
  final ApiClient apiClient;

  AIAnalysisRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<AIAnalysisModel> analyzePlant(int plantId) async {
    try {
      final response = await apiClient.post(
        ApiConstants.aiAnalyze.replaceAll('{plantId}', plantId.toString()),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return AIAnalysisModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw ServerException(message: data['message'] ?? 'Failed to analyze plant');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AIAnalysisModel?> getLatestAnalysis(int plantId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.aiLatest.replaceAll('{plantId}', plantId.toString()),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return AIAnalysisModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return null;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<AIAnalysisModel>> getAnalysisHistory(int plantId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.aiHistory.replaceAll('{plantId}', plantId.toString()),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> historyJson = data['data'] as List<dynamic>;
        return historyJson
            .map((json) => AIAnalysisModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      throw ServerException(message: data['message'] ?? 'Failed to get analysis history');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
