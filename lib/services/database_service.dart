import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';

abstract class DatabaseService<T> {
  DatabaseService(this.table, this.decode);
  final String table;
  final T Function(Map<String, dynamic>) decode;

  Future<R?> query<R>(Future<R> Function(SupabaseClient) operation) async {
    final client = SupabaseConfig.client;
    if (client == null) return null;
    try {
      return await operation(client).timeout(const Duration(seconds: 20));
    } catch (error) {
      debugPrint('Consulta fallida en $table: ${error.runtimeType}');
      return null;
    }
  }

  Future<bool> insert(Map<String, dynamic> data) async {
    return await query((client) async {
          await client.from(table).insert({...data}..remove('id'));
          return true;
        }) ??
        false;
  }

  Future<List<T>?> history() => query((client) async {
    final items = <T>[];
    const size = 500;
    while (true) {
      final rows = await client
          .from(table)
          .select()
          .order('fecha', ascending: true)
          .order('id', ascending: true)
          .range(items.length, items.length + size - 1);
      items.addAll(rows.map(decode));
      if (rows.length < size) return items;
    }
  });

  Stream<T> inserts({void Function(bool)? onConnection}) {
    final client = SupabaseConfig.client;
    if (client == null) return Stream<T>.empty();
    late final StreamController<T> controller;
    RealtimeChannel? channel;
    void fail(Object error) {
      if (controller.hasListener) onConnection?.call(false);
      debugPrint('Error de Realtime en $table: ${error.runtimeType}');
    }

    controller = StreamController<T>(
      onListen: () {
        try {
          channel = client.channel(
            'public:$table:${identityHashCode(controller)}',
          );
          channel!
              .onPostgresChanges(
                event: PostgresChangeEvent.insert,
                schema: 'public',
                table: table,
                callback: (payload) {
                  if (!controller.hasListener) return;
                  try {
                    controller.add(decode(payload.newRecord));
                  } catch (error) {
                    fail(error);
                  }
                },
              )
              .subscribe((status, error) {
                if (controller.hasListener) {
                  onConnection?.call(
                    status == RealtimeSubscribeStatus.subscribed,
                  );
                }
                if (error != null ||
                    status == RealtimeSubscribeStatus.timedOut ||
                    status == RealtimeSubscribeStatus.channelError) {
                  fail(error ?? status);
                }
              });
        } catch (error) {
          fail(error);
          controller.close();
        }
      },
      onCancel: () async {
        final current = channel;
        if (current == null) return;
        try {
          await client.removeChannel(current);
        } catch (error) {
          fail(error);
        }
      },
    );
    return controller.stream;
  }
}
