import 'package:flutter/material.dart';

import '../core/config/supabase_config.dart';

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
      title: Text(role.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        if (MediaQuery.sizeOf(context).width >= 280)
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.logout),
            label: const Text('Salir'),
          )
        else if (MediaQuery.sizeOf(context).width >= 48)
          IconButton(
            tooltip: 'Salir',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.logout),
          ),
      ],
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (SupabaseConfig.client == null)
                  const Text(
                    'Modo local sin Supabase. Inicia AutoTrack con .\\iniciar.ps1 para compartir ubicaciones y alertas.',
                    style: TextStyle(color: Colors.red),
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
