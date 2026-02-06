import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 👈 IMPORTANT
import 'package:intl/date_symbol_data_local.dart';
import './screens/acceuil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔒 FORCER LE MODE PORTRAIT (QIBLA FIX)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // 🔥 LOCALES
  await initializeDateFormatting('en');
  await initializeDateFormatting('fr');
  await initializeDateFormatting('ar');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
