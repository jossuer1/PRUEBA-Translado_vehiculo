import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/location_record.dart';

enum GpsProblem {
  disabled('Activa la ubicación del dispositivo y vuelve a intentarlo.'),
  denied('Permiso de ubicación denegado. Puedes volver a solicitarlo.'),
  blocked(
    'Permiso bloqueado. Habilita la ubicación en los ajustes de la aplicación o del sitio y reintenta.',
  ),
  failure('No se pudo obtener la ubicación. Comprueba la señal y reintenta.');

  const GpsProblem(this.message);
  final String message;
}

class GpsService {
  Future<bool> enabled() => Geolocator.isLocationServiceEnabled();
  Future<LocationPermission> permission() => Geolocator.checkPermission();
  Future<LocationPermission> request() => Geolocator.requestPermission();

  Future<void> authorize({required bool prompt}) async {
    if (!await enabled()) throw GpsProblem.disabled;
    var access = await permission();
    if (access == LocationPermission.denied && prompt && !kIsWeb) {
      access = await request();
    }
    if (access == LocationPermission.deniedForever) throw GpsProblem.blocked;
    // En Chrome la propia solicitud de posición muestra el diálogo.
    if (access == LocationPermission.denied && !kIsWeb) throw GpsProblem.denied;
  }

  Future<LocationRecord> read() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      final point = LocationRecord(
        latitud: pos.latitude,
        longitud: pos.longitude,
        fecha: pos.timestamp,
      );
      if (!point.valid) throw GpsProblem.failure;
      return point;
    } on LocationServiceDisabledException {
      throw GpsProblem.disabled;
    } on PermissionDeniedException {
      throw kIsWeb ? GpsProblem.blocked : GpsProblem.denied;
    }
  }
}
