import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/role.dart';
import '../widgets/dashboard.dart';

class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key});
  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  bool simulated = true;
  double reading = 0;
  int count = 0;
  @override
  Widget build(BuildContext context) => Dashboard(
    role: Role.driver,
    children: [
      Panel(
        children: [
          Text('Acelerómetro', style: Theme.of(context).textTheme.titleLarge),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Usar simulador'),
            subtitle: Text(
              simulated ? 'Sensor simulado' : 'Sensor real · Sin conexión',
            ),
            value: simulated,
            onChanged: (value) => setState(() => simulated = value),
          ),
          Text(
            simulated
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
            value: simulated ? reading : 0,
            onChanged: simulated
                ? (value) => setState(() => reading = value)
                : null,
          ),
          FilledButton.tonalIcon(
            onPressed: simulated
                ? () => setState(() {
                    reading = -9;
                    count++;
                  })
                : null,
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
          title: const Text('Frenazos registrados'),
          subtitle: const Text('Solo simulaciones manuales'),
          trailing: Text(
            '$count',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
    ],
  );
}
