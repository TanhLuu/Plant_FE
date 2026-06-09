import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/chat_model.dart';

abstract class AIAssistantRepository {
  Future<Either<Failure, ChatMessage>> sendMessage(String message);
  Future<Either<Failure, void>> clearChatHistory();
}
