import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/braking_event.dart';
import '../services/acceleration_source.dart';
import '../services/braking_detector.dart';
import '../services/braking_recorder.dart';

class SensorController extends ChangeNotifier {
  SensorController({
    AccelerationSource? real,
    BrakingRecorder? recorder,
    DateTime Function()? clock,
  }) : _real = real ?? RealAccelerometer(),
       _recorder = recorder ?? BrakingRecorder(),
       _clock = clock ?? DateTime.now;
  final AccelerationSource _real;
  final BrakingRecorder _recorder;
  final DateTime Function() _clock;
  final _sim = SimulatedAccelerometer();
  final _detector = BrakingDetector();
  StreamSubscription<double>? _subscription;
  bool _closed = false;
  bool simulated = true;
  bool unavailable = false;
  double? reading;
  int count = 0;
  String status = 'En esta sesión';
  bool get playing => _sim.playing;

  void select(bool useSimulation) {
    if (_closed) return;
    _stop();
    simulated = useSimulation;
    unavailable = false;
    reading = simulated ? 0 : null;
    final source = simulated ? _sim : _real;
    try {
      _subscription = source.readings().listen(
        _sample,
        onError: (Object error) => _failed(),
        onDone: _failed,
        cancelOnError: true,
      );
    } catch (_) {
      _failed();
    }
    notifyListeners();
  }

  void _failed() {
    if (_closed) return;
    unavailable = true;
    reading = null;
    _stop();
    notifyListeners();
  }

  void _sample(double value) {
    if (_closed || !value.isFinite) return;
    final normalized = value.abs() < 0.1 ? 0.0 : value;
    reading = normalized;
    _record(_detector.sample(normalized, _clock(), simulated: simulated));
    notifyListeners();
  }

  void _record(BrakingEvent? event) {
    if (event == null) return;
    final number = ++count;
    status = 'Guardando…';
    _recorder.save(event).then((result) {
      if (_closed || number != count) return;
      status = event.esPeligroso ? 'Peligroso · $result' : result;
      notifyListeners();
    });
  }

  void setValue(double value) {
    if (simulated && !_closed) _sim.setValue(value);
  }

  void simulate() {
    if (simulated && !_closed) _sim.play();
  }

  void _stop() {
    _sim.stop();
    unawaited(_subscription?.cancel());
    _subscription = null;
    _record(_detector.finish());
  }

  @override
  void dispose() {
    _closed = true;
    _stop();
    _sim.dispose();
    super.dispose();
  }
}
