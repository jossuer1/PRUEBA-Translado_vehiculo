import 'package:flutter/material.dart';

import '../core/config/supabase_config.dart';
import '../core/theme/app_theme.dart';
import '../models/role.dart';
import 'driver_screen.dart';
import 'supervisor_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff123971), AppTheme.navy, Color(0xff06152c)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 410),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.blue,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(
                      Icons.local_shipping_rounded,
                      size: 56,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'AutoTrack',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -2,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'Supervisión de traslados vehiculares',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xffbfd2ed), fontSize: 16),
                  ),
                  const SizedBox(height: 48),
                  for (final role in Role.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: role == Role.driver
                              ? AppTheme.blue
                              : Colors.white,
                          foregroundColor: role == Role.driver
                              ? Colors.white
                              : AppTheme.navy,
                          padding: const EdgeInsets.all(20),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => role == Role.driver
                                ? const DriverScreen()
                                : const SupervisorScreen(),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              role == Role.driver
                                  ? Icons.directions_car_filled_rounded
                                  : Icons.monitor_rounded,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Entrar como ${role.label.toLowerCase()}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_forward_rounded),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Text(
                    SupabaseConfig.client == null
                        ? 'Modo local · Supabase sin inicializar. No se guardan datos en la nube ni se comparte la ubicación.'
                        : 'La ubicación se guarda cada 15 s y es accesible con la clave pública. Al calcular la ruta, se comparte con OSRM.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xffbfd2ed)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
