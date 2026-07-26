import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'src/theme.dart';
import 'src/auth_gate.dart';

// Fill from your Supabase project (same values as ta-web/.env)
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const TaParentApp());
}

class TaParentApp extends StatelessWidget {
  const TaParentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تاء',
      theme: taTheme,
      // Arabic-first, RTL from the first frame (Parent PRD §2)
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AuthGate(),
    );
  }
}
