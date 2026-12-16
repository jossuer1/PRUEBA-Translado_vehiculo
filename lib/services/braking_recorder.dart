import '../models/braking_event.dart';
import '../models/location_record.dart';
import '../models/chat_message.dart';
import 'braking_service.dart';
import 'chat_service.dart';

class BrakingRecorder {
  BrakingRecorder({BrakingService? braking, ChatService? chat, this.location})
    : _braking = braking ?? BrakingService(),
      _chat = chat ?? ChatService();
  final BrakingService _braking;
  final ChatService _chat;
  final LocationRecord? Function()? location;
  static const alert =
      'Alerta: se han detectado dos frenazos bruscos en menos de 60 segundos';

  Future<String> save(BrakingEvent event) async {
    final point = location?.call();
    if (point != null && point.valid) {
      event = BrakingEvent(
        fecha: event.fecha,
        aceleracion: event.aceleracion,
        esSimulado: event.esSimulado,
        esPeligroso: event.esPeligroso,
        latitud: point.latitud,
        longitud: point.longitud,
      );
    }
    if (!await _braking.register(event)) return 'Sin guardar en Supabase';
    if (event.esPeligroso) {
      final sent = await _chat.send(
        ChatMessage(
          remitente: Sender.sistema,
          contenido: alert,
          fecha: event.fecha,
        ),
      );
      if (!sent) return 'Frenazo guardado · Error al enviar la alerta';
    }
    return 'Guardado en Supabase';
  }
}
