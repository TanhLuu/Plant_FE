import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class InitChatConnection extends ChatEvent {
  final int consultationId;
  final String token;
  InitChatConnection({required this.consultationId, required this.token});
  @override
  List<Object?> get props => [consultationId, token];
}

class LoadChatHistory extends ChatEvent {
  final int consultationId;
  final int page;
  LoadChatHistory({required this.consultationId, this.page = 1});
  @override
  List<Object?> get props => [consultationId, page];
}

class SendChatMessage extends ChatEvent {
  final int consultationId;
  final String content;
  final String? attachmentUrl;
  final int senderUserId;
  SendChatMessage({
    required this.consultationId,
    required this.content,
    this.attachmentUrl,
    required this.senderUserId,
  });
  @override
  List<Object?> get props => [consultationId, content, attachmentUrl, senderUserId];
}

class MarkChatAsRead extends ChatEvent {
  final int consultationId;
  MarkChatAsRead({required this.consultationId});
  @override
  List<Object?> get props => [consultationId];
}

class MessageReceived extends ChatEvent {
  final Map<String, dynamic> messageJson;
  MessageReceived({required this.messageJson});
  @override
  List<Object?> get props => [messageJson];
}

class DisconnectChat extends ChatEvent {
  final int consultationId;
  DisconnectChat({required this.consultationId});
  @override
  List<Object?> get props => [consultationId];
}

class RateExpert extends ChatEvent {
  final int consultationId;
  final int ratingScore;
  final String? comment;
  RateExpert({
    required this.consultationId,
    required this.ratingScore,
    this.comment,
  });
  @override
  List<Object?> get props => [consultationId, ratingScore, comment];
}

class ChatConnectionStateChanged extends ChatEvent {
  final bool isConnected;
  ChatConnectionStateChanged({required this.isConnected});
  @override
  List<Object?> get props => [isConnected];
}
