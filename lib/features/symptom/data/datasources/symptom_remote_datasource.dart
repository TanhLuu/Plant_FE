import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/symptom_models.dart';

abstract class SymptomRemoteDataSource {
  Future<List<SymptomModel>> getAllSymptoms();
  Future<PlantSymptomModel> recordSymptom(int plantId, RecordSymptomRequestModel request);
  Future<PlantSymptomModel> updateSymptomRecord(int plantId, int symptomRecordId, RecordSymptomRequestModel request);
  Future<void> deleteSymptomRecord(int plantId, int symptomRecordId);
  Future<List<PlantSymptomModel>> getPlantSymptoms(int plantId);
}

class SymptomRemoteDataSourceImpl implements SymptomRemoteDataSource {
  final ApiClient apiClient;

  SymptomRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<SymptomModel>> getAllSymptoms() async {
    try {
      final response = await apiClient.get(ApiConstants.careSymptomsList);

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> symptomsJson = data['data'] as List<dynamic>;
        return symptomsJson
            .map((json) => SymptomModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      throw ServerException(message: data['message'] ?? 'Failed to get symptoms');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PlantSymptomModel> recordSymptom(int plantId, RecordSymptomRequestModel request) async {
    try {
      final response = await apiClient.post(
        ApiConstants.plantSymptom(plantId),
        data: request.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        if (data['data'] != null) {
          return PlantSymptomModel.fromJson(data['data'] as Map<String, dynamic>);
        }
        return PlantSymptomModel(
          id: 0,
          plantId: plantId,
          symptomId: request.symptomId,
          severityLevel: null,
          notes: request.notes,
          recordedAt: DateTime.now(),
        );
      }
      throw ServerException(message: data['message'] ?? 'Failed to record symptom');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PlantSymptomModel> updateSymptomRecord(int plantId, int symptomRecordId, RecordSymptomRequestModel request) async {
    try {
      final response = await apiClient.put(
        ApiConstants.plantSymptomById(plantId, symptomRecordId),
        data: request.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return PlantSymptomModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw ServerException(message: data['message'] ?? 'Failed to update symptom');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteSymptomRecord(int plantId, int symptomRecordId) async {
    try {
      final response = await apiClient.delete(
        ApiConstants.plantSymptomById(plantId, symptomRecordId),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw ServerException(message: data['message'] ?? 'Failed to delete symptom');
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<PlantSymptomModel>> getPlantSymptoms(int plantId) async {
    try {
      final response = await apiClient.get(ApiConstants.careSymptoms(plantId));

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> symptomsJson = data['data'] as List<dynamic>;
        return symptomsJson
            .map((json) => PlantSymptomModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      throw ServerException(message: data['message'] ?? 'Failed to get plant symptoms');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
