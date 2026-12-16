import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/role.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.role});
  final Role role;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final messages = <(Role?, String)>[
    (Role.driver, 'Estoy listo para salir.'),
    (Role.supervisor, 'De acuerdo. Avísame cuando llegues.'),
    (null, 'Traslado iniciado · Ejemplo'),
  ];
  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() => messages.add((widget.role, text)));
    input.clear();
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.role.other.label)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Chat de ejemplo · Los mensajes solo se ven aquí y se borran al salir.',
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final (role, text) = messages[messages.length - 1 - index];
                    final mine = role == widget.role;
                    if (role == null) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            'Sistema · $text',
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              color: AppTheme.green,
                            ),
                          ),
                        ),
                      );
                    }
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: 0.82,
                        child: Align(
                          alignment: mine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: mine ? AppTheme.blue : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: DefaultTextStyle(
                              style: TextStyle(
                                color: mine ? Colors.white : AppTheme.navy,
                                fontSize: 16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    role.label,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(text),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: input,
                        onSubmitted: (_) => send(),
                        textInputAction: TextInputAction.send,
                        decoration: const InputDecoration(
                          hintText: 'Escribe un mensaje',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Enviar',
                      onPressed: send,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
