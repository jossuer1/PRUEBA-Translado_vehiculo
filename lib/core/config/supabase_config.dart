import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publicKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static SupabaseClient? _client;
  static SupabaseClient? get client => _client;

  static Future<void> initialize() async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        !publicKey.startsWith('sb_publishable_')) {
      debugPrint(
        'Supabase sin configurar. Se mantiene el modo de demostración.',
      );
      return;
    }
    try {
      final instance = await Supabase.initialize(
        url: url,
        publishableKey: publicKey,
        // Sin sesiones de usuario. El cliente usa la clave pública del proyecto.
        accessToken: () async => null,
      );
      _client = instance.client;
    } catch (_) {
      debugPrint(
        'No se pudo inicializar Supabase. Se mantiene el modo de demostración.',
      );
    }
  }
}
