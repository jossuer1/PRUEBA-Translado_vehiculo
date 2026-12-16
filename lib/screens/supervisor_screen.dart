import 'package:flutter/material.dart';

import '../controllers/supervisor_controller.dart';
import '../controllers/route_controller.dart';
import '../widgets/route_summary.dart';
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
  late final RouteController route;
  @override
  void initState() {
    super.initState();
    route = RouteController(controller.position);
    controller.start();
  }

  @override
  void dispose() {
    route.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    child: VehicleMap(position: controller.position, route: route),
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
            RouteSummary(controller: route),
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
                  "${event.esSimulado ? 'Simulado' : 'Real'} · ${event.aceleracion.toStringAsFixed(1)} m/s² · ${event.fecha == null ? '' : MaterialLocalizations.of(context).formatShortDate(event.fecha!.toLocal())} ${localTime(event.fecha)}",
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
