import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/role.dart';
import '../screens/chat_screen.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key, required this.role, required this.children});
  final Role role;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: Text(role.label),
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.logout),
          label: const Text('Salir'),
        ),
      ],
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Demostración · Datos de ejemplo sin conexión real',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              const Card(
                color: AppTheme.navy,
                child: ListTile(
                  contentPadding: EdgeInsets.all(14),
                  leading: Icon(
                    Icons.local_shipping_outlined,
                    color: Colors.white,
                    size: 32,
                  ),
                  title: Text(
                    'Traslado en curso',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                  subtitle: Text(
                    'Seguimiento de ubicación inactivo',
                    style: TextStyle(color: Color(0xffc5d7f4)),
                  ),
                ),
              ),
              for (final child in children) ...[
                const SizedBox(height: 14),
                child,
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ChatScreen(role: role)),
                ),
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text('Chat con ${role.other.label.toLowerCase()}'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}
