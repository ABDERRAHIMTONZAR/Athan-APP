import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // 👈 IMPORTANT

import 'theme/theme_controller.dart';
import 'screens/acceuil.dart';
import 'services/adhan_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🌍 INITIALISER LES LOCALES (OBLIGATOIRE)
  await initializeDateFormatting('fr');
  await initializeDateFormatting('en');
  await initializeDateFormatting('ar');
  // ou simplement : await initializeDateFormatting();

  // 🔒 ORIENTATION
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
     
     await AdhanNotificationService.init();
  runApp(
  
    ChangeNotifierProvider(
      create: (_) => ThemeController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: theme.themeMode,

     theme: ThemeData(
  brightness: Brightness.light,
  primarySwatch: Colors.teal,
  scaffoldBackgroundColor: Colors.grey[100],
  cardColor: Colors.white,
),

darkTheme: ThemeData(
  brightness: Brightness.dark,
  primarySwatch: Colors.teal,
  scaffoldBackgroundColor: const Color(0xFF121212),
  cardColor: const Color(0xFF1E1E1E),
),
      home: const SplashScreen(),
    );
  }
}
