import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/chat_model.dart';

abstract class AIAssistantRemoteDataSource {
  Future<ChatMessage> sendMessage(String message);
  Future<void> clearChatHistory();
}

class AIAssistantRemoteDataSourceImpl implements AIAssistantRemoteDataSource {
  final ApiClient apiClient;

  AIAssistantRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ChatMessage> sendMessage(String message) async {
    print('DEBUG: AIAssistantRemoteDataSource.sendMessage called with: $message');
    print('DEBUG: API endpoint: ${ApiConstants.baseUrl}${ApiConstants.aiAssistantChat}');
    try {
      final response = await apiClient.post(
        ApiConstants.aiAssistantChat,
        data: {'Message': message},
      );

      print('DEBUG: Response received: ${response.data}');

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return ChatMessage.fromJson(
          data['data'] as Map<String, dynamic>,
          isUser: false,
        );
      }
      throw ServerException(message: data['message'] ?? 'Failed to send message');
    } on ServerException {
      print('DEBUG: ServerException thrown');
      rethrow;
    } catch (e) {
      print('DEBUG: Exception caught: $e');
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> clearChatHistory() async {
    print('DEBUG: AIAssistantRemoteDataSource.clearChatHistory called');
    try {
      final response = await apiClient.delete(
        '${ApiConstants.aiAssistantChat}/clear',
      );
      print('DEBUG: Clear response: ${response.data}');
    } catch (e) {
      print('DEBUG: Exception caught: $e');
      throw ServerException(message: e.toString());
    }
  }
}
