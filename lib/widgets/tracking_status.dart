import 'package:flutter/material.dart';

import '../controllers/tracking_controller.dart';
import '../core/theme/app_theme.dart';

String localTime(DateTime? date) {
  if (date == null) return 'Sin hora disponible';
  final local = date.toLocal();
  return [
    local.hour,
    local.minute,
    local.second,
  ].map((n) => n.toString().padLeft(2, '0')).join(':');
}

class TrackingStatus extends StatelessWidget {
  const TrackingStatus({super.key, required this.tracking});
  final TrackingController tracking;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: tracking,
    builder: (context, _) {
      final point = tracking.latest;
      final error = tracking.problem;
      return Card(
        color: AppTheme.navy,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: DefaultTextStyle(
            style: const TextStyle(color: Colors.white, height: 1.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  error != null
                      ? 'Seguimiento interrumpido'
                      : point == null
                      ? 'Buscando ubicación…'
                      : 'Seguimiento activo · 15 s',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                if (point != null) ...[
                  Text(
                    'Latitud ${point.latitud.toStringAsFixed(6)} · Longitud ${point.longitud.toStringAsFixed(6)}',
                  ),
                  Text('Última posición · ${localTime(point.fecha)}'),
                ],
                Text(tracking.saving),
                if (error != null) ...[
                  Text(error.message),
                  FilledButton(
                    onPressed: tracking.busy ? null : tracking.retry,
                    child: const Text('Reintentar'),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
