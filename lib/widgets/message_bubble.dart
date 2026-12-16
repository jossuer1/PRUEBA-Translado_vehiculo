import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/chat_message.dart';
import 'tracking_status.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, required this.mine});
  final ChatMessage message;
  final bool mine;
  @override
  Widget build(BuildContext context) {
    final system = message.remitente == Sender.sistema;
    final label = switch (message.remitente) {
      Sender.conductor => 'Conductor',
      Sender.supervisor => 'Supervisor',
      Sender.sistema => 'Sistema',
    };
    final alignment = system
        ? Alignment.center
        : mine
        ? Alignment.centerRight
        : Alignment.centerLeft;
    final color = system
        ? AppTheme.red
        : mine
        ? Colors.white
        : AppTheme.navy;
    return Align(
      alignment: alignment,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * (system ? 0.9 : 0.78),
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: system
              ? const Color(0xffffebee)
              : mine
              ? AppTheme.blue
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: system
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            if (system)
              const Icon(Icons.warning_amber_rounded, color: AppTheme.red),
            Text(
              '$label · ${localTime(message.fecha)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message.contenido,
              textAlign: system ? TextAlign.center : TextAlign.start,
              style: TextStyle(color: color, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
