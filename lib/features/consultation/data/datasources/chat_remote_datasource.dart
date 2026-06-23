import '../../../../core/network/api_client.dart';
import '../models/chat_models.dart';

class ChatRemoteDataSource {
  final ApiClient _apiClient;

  ChatRemoteDataSource(this._apiClient);

  // GET /api/chats/{consultationId}/messages?page=1&pageSize=20
  Future<List<ChatMessageModel>> getChatHistory(
      int consultationId, {
      int page = 1,
      int pageSize = 20,
    }) async {
    final response = await _apiClient.get(
      '/api/chats/$consultationId/messages',
      queryParameters: {'page': page, 'pageSize': pageSize},
    );
    final data = response.data['data'] as List;
    return data.map((json) => ChatMessageModel.fromJson(json)).toList();
  }

  // PUT /api/chats/{consultationId}/read
  Future<void> markAsRead(int consultationId) async {
    await _apiClient.put('/api/chats/$consultationId/read');
  }

  // POST /api/consultations/{consultationId}/rate
  Future<void> rateExpert({
    required int consultationId,
    required int ratingScore,
    String? comment,
  }) async {
    await _apiClient.post(
      '/api/consultations/$consultationId/rate',
      data: {
        'ratingScore': ratingScore,
        'comment': comment,
      },
    );
  }
}
