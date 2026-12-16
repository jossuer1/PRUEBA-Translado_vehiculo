class LocationRecord {
  const LocationRecord({
    this.id,
    required this.latitud,
    required this.longitud,
    this.fecha,
  });
  final int? id;
  final double latitud;
  final double longitud;
  final DateTime? fecha;
  bool get valid => latitud.abs() <= 90 && longitud.abs() <= 180;
  factory LocationRecord.fromJson(Map<String, dynamic> json) => LocationRecord(
    id: json['id'] as int?,
    latitud: (json['latitud'] as num).toDouble(),
    longitud: (json['longitud'] as num).toDouble(),
    fecha: json['fecha'] == null
        ? null
        : DateTime.parse(json['fecha'] as String),
  );
  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'latitud': latitud,
    'longitud': longitud,
    if (fecha != null) 'fecha': fecha!.toUtc().toIso8601String(),
  };
}
