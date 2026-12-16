import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/location_record.dart';
import '../models/braking_event.dart';
import '../services/location_service.dart';
import '../services/braking_service.dart';

class SupervisorController extends ChangeNotifier {
  SupervisorController({
    LocationService? locations,
    BrakingService? brakes,
    DateTime Function()? clock,
  }) : _locations = locations ?? LocationService(),
       _clock = clock ?? DateTime.now,
       _brakes = brakes ?? BrakingService();
  static const maxAge = Duration(seconds: 45);
  final DateTime Function() _clock;
  final age = ValueNotifier<Duration?>(null);
  final stale = ValueNotifier<bool>(false);
  Timer? _timer;

  void _updateAge() {
    final time = position.value?.fecha;
    final elapsed = time == null ? null : _clock().difference(time);
    age.value = elapsed;
    stale.value = elapsed == null || elapsed.isNegative || elapsed >= maxAge;
  }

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
                ? 'Conectado a Supabase'
                : 'Ubicación sin conexión';
            notifyListeners();
            if (connected) _load();
          },
        )
        .listen(_accept, onDone: _offline, onError: (Object e) => _offline());
    _load();
    _events = _brakes
        .watchAlerts(
          onConnection: (ok) {
            _status(ok ? 'Escuchando nuevas alertas' : 'Alertas sin conexión');
            if (ok && !_closed) _loadAlerts();
          },
        )
        .listen(
          (event) => _mergeAlerts([event]),
          onDone: () => _status('Alertas no disponibles'),
          onError: (Object e) => _status('Error al recibir alertas'),
        );
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    final rows = await _brakes.recentAlerts();
    if (rows != null) _mergeAlerts(rows);
  }

  void _mergeAlerts(List<BrakingEvent> rows) {
    if (_closed) return;
    for (final event in rows) {
      if (!event.esPeligroso ||
          (event.id != null && alerts.any((a) => a.id == event.id))) {
        continue;
      }
      alerts.add(event);
    }
    alerts.sort((a, b) {
      final order = (b.fecha?.millisecondsSinceEpoch ?? 0).compareTo(
        a.fecha?.millisecondsSinceEpoch ?? 0,
      );
      return order != 0 ? order : (b.id ?? 0).compareTo(a.id ?? 0);
    });
    if (alerts.length > 5) alerts.removeRange(5, alerts.length);
    notifyListeners();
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
    _updateAge();
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) => _updateAge());
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    age.dispose();
    stale.dispose();
    _points?.cancel();
    _events?.cancel();
    position.dispose();
    super.dispose();
  }
}
