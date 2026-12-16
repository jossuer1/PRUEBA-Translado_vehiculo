enum Sender { conductor, supervisor, sistema }

class ChatMessage {
  const ChatMessage({
    this.id,
    required this.remitente,
    required this.contenido,
    this.fecha,
  });
  final int? id;
  final Sender remitente;
  final String contenido;
  final DateTime? fecha;
  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as int?,
    remitente: Sender.values.byName(json['remitente'] as String),
    contenido: json['contenido'] as String,
    fecha: json['fecha'] == null
        ? null
        : DateTime.parse(json['fecha'] as String),
  );
  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'remitente': remitente.name,
    'contenido': contenido,
    if (fecha != null) 'fecha': fecha!.toUtc().toIso8601String(),
  };
}
