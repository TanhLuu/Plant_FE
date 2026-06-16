import 'dart:convert';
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
        ApiConstants.aiAnalyze(plantId),
      );

      print('[AI_ANALYSIS] analyzePlant raw response: ${response.data}');
      print('[AI_ANALYSIS] analyzePlant raw data string: ${jsonEncode(response.data)}');

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        print('[AI_ANALYSIS] Parsing data: ${data['data']}');
        return AIAnalysisModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw ServerException(message: data['message'] ?? 'Failed to analyze plant');
    } on ServerException {
      rethrow;
    } catch (e, stack) {
      print('[AI_ANALYSIS] analyzePlant error: $e');
      print('[AI_ANALYSIS] Stack trace: $stack');
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AIAnalysisModel?> getLatestAnalysis(int plantId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.aiLatest(plantId),
      );

      print('[AI_ANALYSIS] getLatestAnalysis raw response: ${response.data}');

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        print('[AI_ANALYSIS] Parsing latest data: ${data['data']}');
        return AIAnalysisModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return null;
    } on ServerException {
      rethrow;
    } catch (e, stack) {
      print('[AI_ANALYSIS] getLatestAnalysis error: $e');
      print('[AI_ANALYSIS] Stack trace: $stack');
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<AIAnalysisModel>> getAnalysisHistory(int plantId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.aiHistory(plantId),
      );

      print('[AI_ANALYSIS] getAnalysisHistory raw response: ${response.data}');

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> historyJson = data['data'] as List<dynamic>;
        print('[AI_ANALYSIS] History count: ${historyJson.length}');
        return historyJson
            .map((json) {
              print('[AI_ANALYSIS] Parsing history item: $json');
              return AIAnalysisModel.fromJson(json as Map<String, dynamic>);
            })
            .toList();
      }
      throw ServerException(message: data['message'] ?? 'Failed to get analysis history');
    } on ServerException {
      rethrow;
    } catch (e, stack) {
      print('[AI_ANALYSIS] getAnalysisHistory error: $e');
      print('[AI_ANALYSIS] Stack trace: $stack');
      throw ServerException(message: e.toString());
    }
  }
}
