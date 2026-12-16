import '../models/braking_event.dart';

class BrakingDetector {
  static const threshold = -5.0;
  static const recovery = -1.0;
  static const minimumGap = Duration(seconds: 2);
  static const dangerWindow = Duration(seconds: 60);
  DateTime? _previous, _start;
  double _peak = 0;
  bool _blocked = false;
  bool _simulated = false;

  BrakingEvent? sample(double value, DateTime time, {required bool simulated}) {
    if (!value.isFinite) return null;
    if (value >= recovery) return finish();
    if (_start != null) {
      if (value < _peak) _peak = value;
    } else if (!_blocked && value <= threshold) {
      // Un cruce descartado sigue bloqueado hasta que termine el pulso.
      if (_previous != null && time.difference(_previous!) < minimumGap) {
        _blocked = true;
        return null;
      }
      _start = time;
      _peak = value;
      _simulated = simulated;
    }
    return null;
  }

  BrakingEvent? finish() {
    _blocked = false;
    final start = _start;
    if (start == null) return null;
    final dangerous =
        _previous != null && start.difference(_previous!) < dangerWindow;
    _previous = start;
    _start = null;
    return BrakingEvent(
      fecha: start,
      aceleracion: _peak,
      esSimulado: _simulated,
      esPeligroso: dangerous,
    );
  }
}
