import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

abstract interface class AccelerationSource {
  Stream<double> readings();
}

class RealAccelerometer implements AccelerationSource {
  @override
  Stream<double> readings() =>
      userAccelerometerEventStream(
            samplingPeriod: const Duration(milliseconds: 50),
          )
          // Pantalla hacia el conductor: +Z apunta hacia atrás.
          .map((event) => -event.z)
          .where((value) => value.isFinite)
          .timeout(const Duration(seconds: 3));
}

class SimulatedAccelerometer implements AccelerationSource {
  final _samples = StreamController<double>.broadcast(sync: true);
  Timer? _timer;
  bool get playing => _timer != null;
  @override
  Stream<double> readings() => _samples.stream;
  void setValue(double value) {
    if (!playing) _samples.add(value.clamp(-12.0, 12.0).toDouble());
  }

  void play() {
    if (playing) return;
    const sequence = <double>[0, -2, -6, -8, -4, 0];
    int index = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 420), (_) {
      index++;
      if (index >= sequence.length - 1) stop();
      _samples.add(sequence[index]);
    });
    _samples.add(sequence.first);
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
    _samples.close();
  }
}
