import 'dart:async';

import 'package:autotrack/controllers/sensor_controller.dart';
import 'package:autotrack/models/braking_event.dart';
import 'package:autotrack/models/chat_message.dart';
import 'package:autotrack/services/acceleration_source.dart';
import 'package:autotrack/services/braking_detector.dart';
import 'package:autotrack/services/braking_recorder.dart';
import 'package:autotrack/services/braking_service.dart';
import 'package:autotrack/services/chat_service.dart';
import 'package:flutter_test/flutter_test.dart';

class TestSensor implements AccelerationSource {
  final samples = StreamController<double>.broadcast(sync: true);
  @override
  Stream<double> readings() => samples.stream;
}

class MemoryBrakes extends BrakingService {
  final events = <BrakingEvent>[];
  @override
  Future<bool> register(BrakingEvent event) async {
    events.add(event);
    return true;
  }
}

class MemoryChat extends ChatService {
  final messages = <ChatMessage>[];
  @override
  Future<bool> send(ChatMessage message) async {
    messages.add(message);
    return true;
  }
}

void main() {
  final origin = DateTime.utc(2026, 1, 1);
  late BrakingDetector detector;
  setUp(() => detector = BrakingDetector());
  BrakingEvent? sample(double value, int ms) => detector.sample(
    value,
    origin.add(Duration(milliseconds: ms)),
    simulated: true,
  );
  BrakingEvent? brake(int ms) {
    sample(-6, ms);
    return sample(0, ms + 100);
  }

  test(
    'Un frenazo sostenido guarda el mínimo y la fecha de inicio una sola vez',
    () {
      expect(sample(-4.9, 0), isNull);
      expect(sample(-5, 10), isNull);
      expect(sample(-8, 200), isNull);
      expect(sample(-3, 3000), isNull);
      expect(sample(-6, 4000), isNull);
      final event = sample(-1, 4100)!;
      expect(event.aceleracion, -8);
      expect(event.fecha, origin.add(const Duration(milliseconds: 10)));
      expect(event.esPeligroso, isFalse);
      expect(event.latitud, isNull);
      expect(event.longitud, isNull);
      expect(sample(0, 4200), isNull);
    },
  );
  test('Un pulso prematuro no se reactiva mientras continúa', () {
    brake(0);
    sample(-7, 1999);
    sample(-9, 3000);
    expect(sample(0, 3100), isNull);
    expect(brake(3300)!.esPeligroso, isTrue);
  });
  test(
    'Acepta dos segundos exactos y compara siempre con el último inicio',
    () {
      expect(brake(0)!.esPeligroso, isFalse);
      expect(brake(2000)!.esPeligroso, isTrue);
      expect(brake(61999)!.esPeligroso, isTrue);
      expect(brake(121999)!.esPeligroso, isFalse);
      expect(brake(190000)!.esPeligroso, isFalse);
    },
  );
  test(
    'Cambio de fuente, ruido en reposo, alerta de sistema y cancelación',
    () async {
      final hardware = TestSensor();
      final brakes = MemoryBrakes();
      final chat = MemoryChat();
      var now = origin;
      final sensor = SensorController(
        real: hardware,
        clock: () => now,
        recorder: BrakingRecorder(braking: brakes, chat: chat),
      );
      sensor.select(false);
      hardware.samples.add(0.04);
      expect(sensor.reading, 0);
      hardware.samples.add(-7);
      expect(sensor.reading, -7);
      hardware.samples.add(0);
      await Future<void>.delayed(Duration.zero);
      expect(brakes.events.single.esSimulado, isFalse);
      expect(chat.messages, isEmpty);
      sensor.select(true);
      expect(hardware.samples.hasListener, isFalse);
      hardware.samples.add(-10);
      expect(sensor.reading, 0);
      now = origin.add(const Duration(seconds: 10));
      sensor.setValue(-8);
      sensor.setValue(0);
      await Future<void>.delayed(Duration.zero);
      expect(brakes.events.last.esSimulado, isTrue);
      expect(brakes.events.last.esPeligroso, isTrue);
      expect(chat.messages.single.remitente, Sender.sistema);
      expect(
        chat.messages.single.contenido,
        'Alerta: se han detectado dos frenazos bruscos en menos de 60 segundos',
      );
      sensor.select(false);
      expect(hardware.samples.hasListener, isTrue);
      sensor.dispose();
      expect(hardware.samples.hasListener, isFalse);
      await hardware.samples.close();
    },
  );
  test('Un sensor no disponible permite pasar al simulador', () async {
    final hardware = TestSensor();
    final sensor = SensorController(real: hardware)..select(false);
    hardware.samples.addError(StateError('Sin sensor'));
    await Future<void>.delayed(Duration.zero);
    expect(sensor.unavailable, isTrue);
    sensor.select(true);
    sensor.setValue(3);
    expect(sensor.reading, 3);
    sensor.dispose();
    await hardware.samples.close();
  });
  testWidgets('Secuencia temporal completa e interrupción del temporizador', (
    tester,
  ) async {
    final sensor = SensorController()..select(true);
    final values = <double?>[];
    sensor.addListener(() => values.add(sensor.reading));
    sensor.simulate();
    await tester.pump(const Duration(seconds: 3));
    expect(values.take(6), [0, -2, -6, -8, -4, 0]);
    expect(sensor.count, 1);
    expect(sensor.playing, isFalse);
    sensor.simulate();
    sensor.dispose();
    expect(sensor.playing, isFalse);
  });
}
