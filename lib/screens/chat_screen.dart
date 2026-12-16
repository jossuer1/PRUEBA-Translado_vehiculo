import 'package:flutter/material.dart';

import '../controllers/chat_controller.dart';
import '../models/role.dart';
import '../services/chat_service.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.role, this.service});
  final Role role;
  final ChatService? service;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  late final ChatController chat;
  int count = 0;
  @override
  void initState() {
    super.initState();
    chat = ChatController(widget.role, service: widget.service);
    chat.addListener(_updated);
    chat.start();
  }

  void _updated() {
    if (chat.messages.length == count) return;
    count = chat.messages.length;
    _latest();
  }

  void _latest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> send() async {
    final draft = input.text;
    final ok = await chat.send(draft);
    if (!mounted || !ok) return;
    if (input.text == draft) input.clear();
    _latest();
  }

  @override
  void dispose() {
    chat.removeListener(_updated);
    chat.dispose();
    scroll.dispose();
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
          child: ListenableBuilder(
            listenable: chat,
            builder: (context, _) => Column(
              children: [
                if (chat.loading) const LinearProgressIndicator(),
                if (chat.historyError != null ||
                    (!chat.connected && !chat.loading))
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.center,
                    children: [
                      Text(
                        chat.historyError ?? 'Sin conexión en tiempo real',
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: chat.loading ? null : chat.load,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                Expanded(
                  child: chat.messages.isEmpty
                      ? Center(
                          child: Text(
                            chat.loading
                                ? 'Cargando mensajes…'
                                : chat.historyError == null
                                ? 'Todavía no hay mensajes.'
                                : 'Historial no disponible',
                          ),
                        )
                      : ListView.builder(
                          controller: scroll,
                          reverse: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: chat.messages.length,
                          itemBuilder: (context, index) {
                            final message =
                                chat.messages[chat.messages.length - 1 - index];
                            return MessageBubble(
                              key: ValueKey(message.id),
                              message: message,
                              mine: message.remitente == chat.sender,
                            );
                          },
                        ),
                ),
                if (chat.sendError != null)
                  Text(
                    chat.sendError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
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
                      ValueListenableBuilder(
                        valueListenable: input,
                        builder: (context, value, _) => IconButton.filled(
                          tooltip: 'Enviar',
                          onPressed: chat.sending || value.text.trim().isEmpty
                              ? null
                              : send,
                          icon: chat.sending
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
