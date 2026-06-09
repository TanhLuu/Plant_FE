import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/species_models.dart';

abstract class SpeciesRemoteDataSource {
  Future<List<SpeciesModel>> getAllSpecies();
  Future<SpeciesModel> getSpeciesById(int id);
}

class SpeciesRemoteDataSourceImpl implements SpeciesRemoteDataSource {
  final ApiClient apiClient;

  SpeciesRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<SpeciesModel>> getAllSpecies() async {
    try {
      final response = await apiClient.get(ApiConstants.species);

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> speciesJson = data['data'] as List<dynamic>;
        return speciesJson
            .map((json) => SpeciesModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw ServerException(message: data['message'] ?? 'Failed to get species');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<SpeciesModel> getSpeciesById(int id) async {
    try {
      final response = await apiClient.get('${ApiConstants.species}/$id');

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return SpeciesModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Species not found');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
