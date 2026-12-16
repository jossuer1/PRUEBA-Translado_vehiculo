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
    child: VehicleMap(
      position: controller.position,
      route: route,
      stale: controller.stale,
    ),
    builder: (context, map) => Dashboard(
      role: Role.supervisor,
      children: [
        Panel(
          children: [
            _PositionStatus(controller),
            Text(
              controller.tracking,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            map!,
            const SizedBox(height: 8),
            ValueListenableBuilder(
              valueListenable: controller.stale,
              builder: (context, stale, _) => Text(
                stale
                    ? 'Gris · Última ubicación conocida    Rojo · Punto de entrega'
                    : 'Azul · Vehículo    Rojo · Punto de entrega',
              ),
            ),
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

class _PositionStatus extends StatelessWidget {
  const _PositionStatus(this.controller);
  final SupervisorController controller;

  String _elapsed(Duration? age) {
    if (age == null || age.isNegative) return 'Antigüedad desconocida';
    if (age.inDays > 0) return 'Hace ${age.inDays} d ${age.inHours % 24} h';
    if (age.inHours > 0) {
      return 'Hace ${age.inHours} h ${age.inMinutes % 60} min';
    }
    if (age.inMinutes > 0) {
      return 'Hace ${age.inMinutes} min ${age.inSeconds % 60} s';
    }
    return 'Hace ${age.inSeconds} s';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      controller.position,
      controller.age,
      controller.stale,
    ]),
    builder: (context, _) {
      final point = controller.position.value;
      final stale = controller.stale.value;
      final color = point == null
          ? Colors.grey.shade700
          : stale
          ? AppTheme.red
          : AppTheme.green;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, color: color, size: 12),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  point == null
                      ? 'Esperando ubicación del vehículo…'
                      : stale
                      ? 'Sin ubicación actual'
                      : 'Seguimiento activo',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: color),
                ),
              ),
            ],
          ),
          if (point != null) ...[
            Text(
              '${stale ? "Última ubicación conocida" : "Última posición"} · ${localTime(point.fecha)}',
            ),
            Text(_elapsed(controller.age.value)),
          ],
        ],
      );
    },
  );
}
