import '../models/chat_message.dart';
import 'database_service.dart';

class ChatService extends DatabaseService<ChatMessage> {
  ChatService() : super('mensajes', ChatMessage.fromJson);
  Future<bool> send(ChatMessage message) => insert(message.toJson());
  Future<List<ChatMessage>?> getHistory() => history();
  Stream<ChatMessage> watchMessages() => inserts();
}
