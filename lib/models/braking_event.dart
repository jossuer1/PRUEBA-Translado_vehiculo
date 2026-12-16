class BrakingEvent {
  const BrakingEvent({
    this.id,
    this.latitud,
    this.longitud,
    required this.aceleracion,
    required this.esSimulado,
    this.esPeligroso = false,
    this.fecha,
  });
  final int? id;
  final double? latitud;
  final double? longitud;
  final double aceleracion;
  final bool esSimulado;
  final bool esPeligroso;
  final DateTime? fecha;
  factory BrakingEvent.fromJson(Map<String, dynamic> json) => BrakingEvent(
    id: json['id'] as int?,
    latitud: (json['latitud'] as num?)?.toDouble(),
    longitud: (json['longitud'] as num?)?.toDouble(),
    aceleracion: (json['aceleracion'] as num).toDouble(),
    esSimulado: json['es_simulado'] as bool,
    esPeligroso: json['es_peligroso'] as bool? ?? false,
    fecha: json['fecha'] == null
        ? null
        : DateTime.parse(json['fecha'] as String),
  );
  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'latitud': latitud,
    'longitud': longitud,
    'aceleracion': aceleracion,
    'es_simulado': esSimulado,
    'es_peligroso': esPeligroso,
    if (fecha != null) 'fecha': fecha!.toUtc().toIso8601String(),
  };
}
