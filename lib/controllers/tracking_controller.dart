import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/config/tracking_config.dart';
import '../models/location_record.dart';
import '../services/gps_service.dart';
import '../services/location_service.dart';

class TrackingController extends ChangeNotifier {
  TrackingController({GpsService? gps, LocationService? storage})
    : _gps = gps ?? GpsService(),
      _storage = storage ?? LocationService();
  final GpsService _gps;
  final LocationService _storage;
  LocationRecord? latest;
  GpsProblem? problem;
  String saving = 'Sin envíos';
  Timer? _timer;
  bool _active = false, _busy = false, _disposed = false;
  int _generation = 0;
  bool get busy => _busy;
  bool get active => _active;

  void start() {
    if (_disposed || _active) return;
    _active = true;
    _timer = Timer.periodic(TrackingConfig.interval, (_) => _update());
    _update(prompt: true);
  }

  void pause() {
    _active = false;
    _generation++;
    _timer?.cancel();
    _timer = null;
  }

  void retry() => _update(prompt: true);

  Future<void> _update({bool prompt = false}) async {
    if (!_active ||
        _busy ||
        (!prompt && problem != null && problem != GpsProblem.failure)) {
      return;
    }
    final generation = _generation;
    _busy = true;
    problem = null;
    notifyListeners();
    try {
      await _gps.authorize(prompt: prompt);
      if (generation != _generation) return;
      final point = await _gps.read();
      if (generation != _generation) return;
      if (!point.valid) throw GpsProblem.failure;
      latest = point;
      saving = 'Guardando en Supabase…';
      notifyListeners();
      if (generation != _generation) return;
      try {
        final saved = await _storage.save(point);
        saving = saved
            ? 'Guardada en Supabase'
            : 'Sin guardar · Revisa la conexión o configuración';
      } catch (_) {
        saving = 'Error al guardar en Supabase';
      }
    } catch (error) {
      if (generation == _generation) {
        problem = error is GpsProblem ? error : GpsProblem.failure;
      }
    } finally {
      _busy = false;
      if (_active) {
        if (generation != _generation) {
          _update(prompt: true);
        } else {
          notifyListeners();
        }
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    pause();
    super.dispose();
  }
}
