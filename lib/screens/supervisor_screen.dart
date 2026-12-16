import 'dart:async';

import 'package:flutter/material.dart';

import '../services/braking_service.dart';
import '../models/braking_event.dart';

import '../core/theme/app_theme.dart';
import '../models/role.dart';
import '../widgets/dashboard.dart';

class SupervisorScreen extends StatefulWidget {
  const SupervisorScreen({super.key});
  @override
  State<SupervisorScreen> createState() => _SupervisorScreenState();
}

class _SupervisorScreenState extends State<SupervisorScreen> {
  late final StreamSubscription<BrakingEvent> subscription;
  final alerts = <BrakingEvent>[];
  String connection = 'Conectando con Supabase…';
  void showStatus(String text) {
    if (mounted) setState(() => connection = text);
  }

  @override
  void initState() {
    super.initState();
    subscription = BrakingService()
        .watchAlerts(
          onConnection: (connected) => showStatus(
            connected ? 'Escuchando nuevas alertas' : 'Alertas sin conexión',
          ),
        )
        .listen(
          (event) {
            if (!mounted) return;
            setState(() {
              alerts.insert(0, event);
              if (alerts.length > 5) alerts.removeLast();
            });
          },
          onDone: () =>
              showStatus('Alertas no disponibles · Revisa la configuración'),
          onError: (Object error) => showStatus('Error al recibir alertas'),
        );
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dashboard(
    role: Role.supervisor,
    children: [
      Panel(
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xffeaf2ff),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              children: [
                Icon(Icons.map_outlined, size: 52, color: AppTheme.blue),
                SizedBox(height: 8),
                Text('Mapa aún no disponible'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Metric('Distancia restante', '18,4 km')),
              SizedBox(width: 10),
              Expanded(child: _Metric('Llegada estimada', '25 min')),
            ],
          ),
          const SizedBox(height: 14),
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
          Text(connection),
          for (final event in alerts)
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
  );
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.blue,
            ),
          ),
        ],
      ),
    ),
  );
}
