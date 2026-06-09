import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/plant_models.dart';

abstract class PlantRemoteDataSource {
  Future<List<PlantModel>> getMyPlants();
  Future<PlantModel> getPlantById(int id);
  Future<PlantModel> createPlant(CreatePlantRequestModel request);
  Future<PlantModel> updatePlant(int id, UpdatePlantRequestModel request);
  Future<void> deletePlant(int id);
}

class PlantRemoteDataSourceImpl implements PlantRemoteDataSource {
  final ApiClient apiClient;

  PlantRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<PlantModel>> getMyPlants() async {
    try {
      final response = await apiClient.get(ApiConstants.plants);

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> plantsJson = data['data'] as List<dynamic>;
        return plantsJson
            .map((json) => PlantModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw ServerException(message: data['message'] ?? 'Failed to get plants');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PlantModel> getPlantById(int id) async {
    try {
      final response = await apiClient.get('${ApiConstants.plants}/$id');

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return PlantModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Plant not found');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PlantModel> createPlant(CreatePlantRequestModel request) async {
    try {
      final response = await apiClient.post(
        ApiConstants.plants,
        data: request.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return PlantModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Failed to create plant');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PlantModel> updatePlant(int id, UpdatePlantRequestModel request) async {
    try {
      final response = await apiClient.put(
        '${ApiConstants.plants}/$id',
        data: request.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return PlantModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Failed to update plant');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deletePlant(int id) async {
    try {
      final response = await apiClient.delete('${ApiConstants.plants}/$id');

      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw ServerException(message: data['message'] ?? 'Failed to delete plant');
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
