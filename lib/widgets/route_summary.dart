import 'package:flutter/material.dart';

import '../controllers/route_controller.dart';
import '../core/theme/app_theme.dart';
import 'tracking_status.dart';

class RouteSummary extends StatelessWidget {
  const RouteSummary({super.key, required this.controller});
  final RouteController controller;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final route = controller.result;
      final time = controller.lastQuery;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Metric(
                  'Distancia restante',
                  route?.distanceLabel ?? '—',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Metric('Tiempo estimado', route?.durationLabel ?? '—'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (time != null)
            Text(
              'Última consulta · ${localTime(time)} · OSRM',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (controller.failed)
            const Text(
              'No se puede calcular el tiempo de llegada',
              style: TextStyle(color: AppTheme.red),
            ),
          OutlinedButton.icon(
            onPressed:
                controller.loading || controller.position.value?.valid != true
                ? null
                : controller.refresh,
            icon: controller.loading
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            label: Text(
              controller.loading
                  ? 'Calculando…'
                  : controller.failed
                  ? 'Reintentar'
                  : 'Actualizar ruta',
            ),
          ),
        ],
      );
    },
  );
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xffedf4ff),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppTheme.blue,
          ),
        ),
      ],
    ),
  );
}
