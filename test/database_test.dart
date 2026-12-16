import 'package:flutter_test/flutter_test.dart';
import 'package:autotrack/models/location_record.dart';
import 'package:autotrack/models/braking_event.dart';
import 'package:autotrack/models/chat_message.dart';
import 'package:autotrack/services/location_service.dart';
import 'package:autotrack/services/braking_service.dart';
import 'package:autotrack/services/chat_service.dart';

void main() {
  const location = LocationRecord(latitud: 0, longitud: -78);
  const event = BrakingEvent(aceleracion: -8, esSimulado: true);
  const message = ChatMessage(remitente: Sender.sistema, contenido: 'Ejemplo');
  test('Ubicación con coordenadas enteras y fecha UTC', () {
    final json = {
      'id': 4,
      'latitud': 0,
      'longitud': -78,
      'fecha': '2026-01-01T00:00:00.000Z',
    };
    expect(LocationRecord.fromJson(json).toJson(), json);
    expect(location.toJson().keys, unorderedEquals(['latitud', 'longitud']));
  });
  test('Frenazo sin ubicación y peligro predeterminado', () {
    final copy = BrakingEvent.fromJson(event.toJson());
    expect(copy.latitud, isNull);
    expect(copy.longitud, isNull);
    expect(copy.esPeligroso, isFalse);
    expect(copy.esSimulado, isTrue);
    expect(
      BrakingEvent.fromJson({...event.toJson(), 'es_peligroso': true})
          .esPeligroso,
      isTrue,
    );
  });
  test('El chat solo admite los tres remitentes previstos', () {
    for (final sender in Sender.values) {
      final json = {'remitente': sender.name, 'contenido': 'Hola'};
      expect(ChatMessage.fromJson(json).toJson(), json);
    }
    expect(
      () => ChatMessage.fromJson({'remitente': 'otro', 'contenido': 'Hola'}),
      throwsArgumentError,
    );
  });
  test(
    'Sin cliente las consultas y suscripciones terminan sin conexión',
    () async {
      final locations = LocationService();
      final braking = BrakingService();
      final chat = ChatService();
      expect(await locations.save(location), isFalse);
      expect(await locations.latest(), isNull);
      expect(await braking.register(event), isFalse);
      expect(await braking.getEvents(), isNull);
      expect(await chat.send(message), isFalse);
      expect(await chat.getHistory(), isNull);
      await expectLater(locations.watchLocations(), emitsDone);
      await expectLater(braking.watchAlerts(), emitsDone);
      await expectLater(chat.watchMessages(), emitsDone);
    },
  );
}
