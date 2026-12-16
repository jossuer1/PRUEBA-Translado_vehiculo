import '../controllers/tracking_controller.dart';
import '../services/braking_recorder.dart';
import '../widgets/tracking_status.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../controllers/sensor_controller.dart';

import '../core/theme/app_theme.dart';
import '../models/role.dart';
import '../widgets/dashboard.dart';

class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key});
  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  final tracking = TrackingController();
  late final sensor = SensorController(
    recorder: BrakingRecorder(location: () => tracking.latest),
  );
  late final AppLifecycleListener lifecycle;
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onHide: tracking.pause,
      onShow: tracking.start,
    );
    tracking.start();
    sensor.select(kIsWeb);
  }

  @override
  void dispose() {
    lifecycle.dispose();
    tracking.dispose();
    sensor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (popped, _) {
      if (popped) tracking.pause();
    },
    child: ListenableBuilder(
      listenable: sensor,
      builder: (context, _) {
        final simulated = sensor.simulated;
        final reading = sensor.reading;
        final count = sensor.count;
        final enabled = simulated && !sensor.playing;
        return Dashboard(
          role: Role.driver,
          children: [
            TrackingStatus(tracking: tracking),
            Panel(
              children: [
                Text(
                  'Acelerómetro',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Usar simulador'),
                  subtitle: Text(
                    simulated
                        ? 'Sensor simulado'
                        : sensor.unavailable
                        ? 'Sensor real no disponible · Usa el simulador'
                        : reading == null
                        ? 'Sensor real · Esperando datos'
                        : 'Sensor real · Eje −Z',
                  ),
                  value: simulated,
                  onChanged: sensor.select,
                ),
                Text(
                  reading != null
                      ? '${reading.toStringAsFixed(1).replaceFirst('.', ',')} m/s²'
                      : '— m/s²',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.blue,
                  ),
                ),
                Slider(
                  min: -12,
                  max: 12,
                  divisions: 240,
                  value: simulated ? reading ?? 0 : 0,
                  onChanged: enabled ? sensor.setValue : null,
                  onChangeEnd: enabled ? (_) => sensor.setValue(0) : null,
                ),
                FilledButton.tonalIcon(
                  onPressed: enabled ? sensor.simulate : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xffffebee),
                    foregroundColor: AppTheme.red,
                  ),
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: const Text('Simular frenazo'),
                ),
              ],
            ),
            Card(
              child: ListTile(
                leading: Icon(
                  count == 0
                      ? Icons.check_circle_outline
                      : Icons.warning_amber_rounded,
                  color: count == 0 ? AppTheme.green : AppTheme.red,
                ),
                title: const Text('Frenazos detectados'),
                subtitle: Text(sensor.status),
                trailing: Text(
                  '$count',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
