import '../models/chat_message.dart';
import 'database_service.dart';

class ChatService extends DatabaseService<ChatMessage> {
  ChatService() : super('mensajes', ChatMessage.fromJson);
  Future<bool> send(ChatMessage message) async =>
      await sendConfirmed(message) != null;
  Future<ChatMessage?> sendConfirmed(ChatMessage message) =>
      query((client) async {
        final row = await client
            .from(table)
            .insert({...message.toJson()}..remove('id'))
            .select()
            .single();
        return decode(row);
      });
  Future<List<ChatMessage>?> getHistory() => history();
  Stream<ChatMessage> watchMessages({void Function(bool)? onConnection}) =>
      inserts(onConnection: onConnection);
}
