import 'package:flutter/material.dart';

import '../controllers/supervisor_controller.dart';
import '../core/theme/app_theme.dart';
import '../models/role.dart';
import '../widgets/dashboard.dart';
import '../widgets/vehicle_map.dart';
import '../widgets/tracking_status.dart';

class SupervisorScreen extends StatefulWidget {
  const SupervisorScreen({super.key});
  @override
  State<SupervisorScreen> createState() => _SupervisorScreenState();
}

class _SupervisorScreenState extends State<SupervisorScreen> {
  final controller = SupervisorController();
  @override
  void initState() {
    super.initState();
    controller.start();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    child: VehicleMap(position: controller.position),
    builder: (context, map) => Dashboard(
      role: Role.supervisor,
      children: [
        Panel(
          children: [
            Text(
              controller.tracking,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ValueListenableBuilder(
              valueListenable: controller.position,
              builder: (context, point, _) => Text(
                point == null
                    ? 'Esperando ubicación del vehículo…'
                    : 'Última posición · ${localTime(point.fecha)}',
              ),
            ),
            const SizedBox(height: 12),
            map!,
            const SizedBox(height: 8),
            const Text('Azul · Vehículo    Rojo · Punto de entrega'),
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Ruta de ejemplo. La actualización aún no está disponible.',
                  ),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar ruta'),
            ),
          ],
        ),
        Panel(
          children: [
            Text(
              'Alertas de conducción peligrosa',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(controller.connection),
            for (final event in controller.alerts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppTheme.red,
                ),
                title: const Text(
                  'Frenazo brusco',
                  style: TextStyle(color: AppTheme.red),
                ),
                subtitle: Text(
                  "${event.esSimulado ? 'Simulado' : 'Real'} · ${event.aceleracion.toStringAsFixed(1)} m/s² · ${event.fecha == null ? '' : TimeOfDay.fromDateTime(event.fecha!.toLocal()).format(context)}",
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
