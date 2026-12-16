import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../core/config/tracking_config.dart';
import '../models/location_record.dart';
import '../models/route_info.dart';

class RouteService {
  RouteService({
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
  }) : _client = client ?? http.Client();
  final http.Client _client;
  final Duration timeout;
  void dispose() => _client.close();

  Future<RouteInfo> fetch(LocationRecord origin) async {
    if (!origin.valid) throw ArgumentError('Origen inválido');
    const end = TrackingConfig.destination;
    final coords =
        '${origin.longitud},${origin.latitud};${end.longitude},${end.latitude}';
    final uri = Uri.https(
      'router.project-osrm.org',
      '/route/v1/driving/$coords',
      {'overview': 'full', 'geometries': 'geojson'},
    );
    final response = await _client.get(uri).timeout(timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('OSRM HTTP ${response.statusCode}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map || data['code'] != 'Ok') {
      throw const FormatException('Respuesta de OSRM inválida');
    }
    final routes = data['routes'];
    if (routes is! List || routes.isEmpty || routes.first is! Map) {
      throw const FormatException('Sin rutas');
    }
    final route = routes.first as Map;
    final geometry = route['geometry'];
    if (geometry is! Map || geometry['type'] != 'LineString') {
      throw const FormatException('Geometría inválida');
    }
    final coordinates = geometry['coordinates'];
    if (coordinates is! List || coordinates.length < 2) {
      throw const FormatException('Ruta incompleta');
    }
    final points = <LatLng>[];
    for (final pair in coordinates) {
      if (pair is! List ||
          pair.length < 2 ||
          pair[0] is! num ||
          pair[1] is! num) {
        throw const FormatException('Punto inválido');
      }
      final lon = (pair[0] as num).toDouble();
      final lat = (pair[1] as num).toDouble();
      if (!lon.isFinite || !lat.isFinite || lon.abs() > 180 || lat.abs() > 90) {
        throw const FormatException('Punto fuera de rango');
      }
      points.add(LatLng(lat, lon));
    }
    return RouteInfo(
      meters: _metric(route['distance']),
      seconds: _metric(route['duration']),
      points: List.unmodifiable(points),
    );
  }

  double _metric(Object? value) {
    if (value is! num || !value.isFinite || value < 0) {
      throw const FormatException('Medida inválida');
    }
    return value.toDouble();
  }
}
