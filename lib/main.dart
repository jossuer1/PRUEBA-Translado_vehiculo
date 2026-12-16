import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const AutoTrackApp());
}

class AutoTrackApp extends StatelessWidget {
  const AutoTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      title: 'AutoTrack',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
