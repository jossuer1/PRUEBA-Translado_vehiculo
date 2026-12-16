import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../models/role.dart';
import '../services/chat_service.dart';

class ChatController extends ChangeNotifier {
  ChatController(this.role, {ChatService? service})
    : _service = service ?? ChatService();
  final Role role;
  final ChatService _service;
  final _byId = <int, ChatMessage>{};
  List<ChatMessage> messages = const [];
  Sender get sender =>
      role == Role.driver ? Sender.conductor : Sender.supervisor;
  bool loading = false, sending = false, connected = false;
  bool _closed = false, _reload = false;
  String? historyError, sendError;
  StreamSubscription<ChatMessage>? _subscription;

  void start() {
    if (_closed || _subscription != null) return;
    _subscription = _service
        .watchMessages(onConnection: _connection)
        .listen(
          (message) => _merge([message]),
          onError: (Object error) => _connection(false),
          onDone: () => _connection(false),
        );
    load();
  }

  void _connection(bool online) {
    if (_closed) return;
    final joined = online && !connected;
    connected = online;
    notifyListeners();
    // Recupera inserciones entre el SELECT inicial y la suscripción efectiva.
    if (joined) load();
  }

  Future<void> load() async {
    if (_closed) return;
    if (loading) {
      _reload = true;
      return;
    }
    loading = true;
    historyError = null;
    notifyListeners();
    try {
      final rows = await _service.getHistory();
      if (_closed) return;
      if (rows == null) throw StateError('Sin historial');
      _merge(rows);
    } catch (_) {
      historyError = 'No se pudo cargar el historial.';
    } finally {
      loading = false;
      if (!_closed) {
        notifyListeners();
        if (_reload) {
          _reload = false;
          load();
        }
      }
    }
  }

  void _merge(Iterable<ChatMessage> rows) {
    if (_closed) return;
    final before = _byId.length;
    for (final row in rows) {
      final id = row.id;
      if (id != null) _byId.putIfAbsent(id, () => row);
    }
    if (before == _byId.length) return;
    messages = _byId.values.toList()
      ..sort((a, b) {
        final order = (a.fecha?.microsecondsSinceEpoch ?? 0).compareTo(
          b.fecha?.microsecondsSinceEpoch ?? 0,
        );
        return order == 0 ? a.id!.compareTo(b.id!) : order;
      });
    notifyListeners();
  }

  Future<bool> send(String draft) async {
    final text = draft.trim();
    if (_closed || sending || text.isEmpty) return false;
    sending = true;
    sendError = null;
    notifyListeners();
    try {
      final saved = await _service.sendConfirmed(
        ChatMessage(remitente: sender, contenido: text),
      );
      if (saved?.id == null) throw StateError('Sin confirmación');
      _merge([saved!]);
      return true;
    } catch (_) {
      sendError = 'No se pudo confirmar el envío. Inténtalo de nuevo.';
      return false;
    } finally {
      sending = false;
      if (!_closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
