import 'dart:async';

import 'package:autotrack/controllers/chat_controller.dart';
import 'package:autotrack/models/chat_message.dart';
import 'package:autotrack/models/role.dart';
import 'package:autotrack/screens/chat_screen.dart';
import 'package:autotrack/services/chat_service.dart';
import 'package:autotrack/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ChatMessage row(int id, {Sender from = Sender.conductor, int? second}) =>
    ChatMessage(
      id: id,
      remitente: from,
      contenido: 'Texto $id',
      fecha: DateTime.utc(2026, 1, 1, 10, 0, second ?? id),
    );

class TestChat extends ChatService {
  final stream = StreamController<ChatMessage>.broadcast(sync: true);
  final stored = <ChatMessage>[];
  Completer<List<ChatMessage>?>? pending;
  void Function(bool)? connection;
  int writes = 0;
  bool fail = false;
  @override
  Future<List<ChatMessage>?> getHistory() =>
      pending?.future ?? Future.value(stored);
  @override
  Stream<ChatMessage> watchMessages({void Function(bool)? onConnection}) {
    connection = onConnection;
    return stream.stream;
  }

  @override
  Future<ChatMessage?> sendConfirmed(ChatMessage draft) async {
    writes++;
    if (fail) return null;
    final saved = ChatMessage(
      id: 100,
      contenido: draft.contenido,
      remitente: draft.remitente,
      fecha: DateTime.utc(2026),
    );
    stream.add(saved);
    return saved;
  }
}

void main() {
  late TestChat service;
  setUp(() => service = TestChat());
  tearDown(() => service.stream.close());
  testWidgets('Combina historial pendiente, empates y eventos en vivo por id', (
    tester,
  ) async {
    service.pending = Completer();
    final chat = ChatController(Role.driver, service: service)
      ..start()
      ..start();
    expect(chat.loading, isTrue);
    service.stream.add(row(4));
    service.stream.add(row(3));
    service.pending!.complete([row(3), row(2, second: 1), row(1)]);
    await tester.pump();
    expect(chat.messages.map((e) => e.id), [1, 2, 3, 4]);
    expect(chat.loading, isFalse);
    chat.dispose();
    expect(service.stream.hasListener, isFalse);
  });
  testWidgets(
    'Reabre sin duplicar la suscripción y recupera mensajes al reconectar',
    (tester) async {
      for (int i = 0; i < 2; i++) {
        final chat = ChatController(Role.driver, service: service)..start();
        await tester.pump();
        service.stored.add(row(i + 1));
        service.connection!(true);
        await tester.pump();
        expect(chat.messages.length, i + 1);
        chat.dispose();
        expect(service.stream.hasListener, isFalse);
      }
    },
  );
  test(
    'Valida el contenido y evita duplicar el eco del envío confirmado',
    () async {
      final chat = ChatController(Role.supervisor, service: service)..start();
      expect(await chat.send('  '), isFalse);
      expect(service.writes, 0);
      final sending = chat.send(' Hola ');
      expect(chat.sending, isTrue);
      expect(await chat.send('Hola'), isFalse);
      expect(await sending, isTrue);
      expect(chat.messages.single.contenido, 'Hola');
      expect(chat.messages.single.remitente, Sender.supervisor);
      expect(service.writes, 1);
      chat.dispose();
    },
  );
  testWidgets('Vacío, error con borrador, reintento y alerta de sistema', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(role: Role.driver, service: service),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Todavía no hay mensajes.'), findsOneWidget);
    service.fail = true;
    await tester.enterText(find.byType(TextField), 'Mensaje');
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pumpAndSettle();
    final input = tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(input.text, 'Mensaje');
    expect(find.byType(MessageBubble), findsNothing);
    service.fail = false;
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pumpAndSettle();
    expect(input.text, isEmpty);
    expect(
      tester.widget<MessageBubble>(find.byType(MessageBubble)).mine,
      isTrue,
    );
    service.stream.add(row(1, from: Sender.sistema));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sistema ·'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(service.stream.hasListener, isFalse);
  });
  testWidgets('Cerrar durante la consulta descarta el historial tardío', (
    tester,
  ) async {
    service.pending = Completer();
    final chat = ChatController(Role.driver, service: service)..start();
    chat.dispose();
    service.pending!.complete([row(1)]);
    await tester.pump();
    expect(chat.messages, isEmpty);
    expect(service.stream.hasListener, isFalse);
  });
}
