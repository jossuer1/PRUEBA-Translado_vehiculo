import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/location_record.dart';
import '../models/braking_event.dart';
import '../services/location_service.dart';
import '../services/braking_service.dart';

class SupervisorController extends ChangeNotifier {
  SupervisorController({LocationService? locations, BrakingService? brakes})
    : _locations = locations ?? LocationService(),
      _brakes = brakes ?? BrakingService();
  final LocationService _locations;
  final BrakingService _brakes;
  final position = ValueNotifier<LocationRecord?>(null);
  final alerts = <BrakingEvent>[];
  String connection = 'Conectando alertas…';
  String tracking = 'Conectando con Supabase…';
  StreamSubscription<LocationRecord>? _points;
  StreamSubscription<BrakingEvent>? _events;
  bool _closed = false;
  void start() {
    if (_closed || _points != null) return;
    _points = _locations
        .watchLocations(
          onConnection: (connected) {
            if (_closed) return;
            tracking = connected
                ? 'Seguimiento en tiempo real'
                : 'Ubicación sin conexión';
            notifyListeners();
            if (connected) _load();
          },
        )
        .listen(_accept, onDone: _offline, onError: (Object e) => _offline());
    _load();
    _events = _brakes
        .watchAlerts(
          onConnection: (ok) => _status(
            ok ? 'Escuchando nuevas alertas' : 'Alertas sin conexión',
          ),
        )
        .listen(
          (event) {
            if (_closed) return;
            alerts.insert(0, event);
            if (alerts.length > 5) alerts.removeLast();
            notifyListeners();
          },
          onDone: () => _status('Alertas no disponibles'),
          onError: (Object e) => _status('Error al recibir alertas'),
        );
  }

  void _status(String value) {
    if (_closed) return;
    connection = value;
    notifyListeners();
  }

  void _offline() {
    if (_closed) return;
    tracking = 'Sin seguimiento en vivo · Revisa Supabase';
    notifyListeners();
  }

  Future<void> _load() async {
    final point = await _locations.latest();
    if (point != null) _accept(point);
  }

  void _accept(LocationRecord point) {
    if (_closed || !point.valid) return;
    final old = position.value;
    if (old != null) {
      final order =
          point.fecha?.compareTo(old.fecha ?? DateTime.utc(1970)) ?? 0;
      if (order < 0 || (order == 0 && (point.id ?? 0) <= (old.id ?? 0))) return;
    }
    position.value = point;
  }

  @override
  void dispose() {
    _closed = true;
    _points?.cancel();
    _events?.cancel();
    position.dispose();
    super.dispose();
  }
}
