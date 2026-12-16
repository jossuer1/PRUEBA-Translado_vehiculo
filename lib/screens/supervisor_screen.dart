import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/role.dart';
import '../widgets/dashboard.dart';

class SupervisorScreen extends StatelessWidget {
  const SupervisorScreen({super.key});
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
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.warning_amber_rounded, color: AppTheme.red),
            title: Text(
              'Frenazo brusco',
              style: TextStyle(color: AppTheme.red),
            ),
            subtitle: Text('Alerta de ejemplo · 10:35'),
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
