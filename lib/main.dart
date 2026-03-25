import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:provider/provider.dart';
import 'package:garden_soul/providers/terminal_provider.dart';
import 'package:garden_soul/providers/hardware_provider.dart';
import 'package:garden_soul/providers/settings_provider.dart';
import 'package:garden_soul/theme/app_theme.dart';
import 'package:garden_soul/screens/start_screen.dart';
import 'package:garden_soul/screens/console_screen.dart';
import 'package:garden_soul/screens/setup_screen.dart';

// This is the starting point of your whole app!
void main() async {
  // We need this line to make sure Flutter is ready to talk to the phone's hardware.
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize the Gemma AI engine.
  await FlutterGemma.initialize();
  
  runApp(
    MultiProvider(
      providers: [
        // We have three main "Brains" for the app now:
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => HardwareProvider()),
        ChangeNotifierProvider(create: (_) => TerminalProvider()),
      ],
      child: const GardenSoulApp(),
    ),
  );
}

class GardenSoulApp extends StatelessWidget {
  const GardenSoulApp({super.key});

  @override
  Widget build(BuildContext context) {
    // We "watch" the settings provider so the app updates if you change colors or names.
    final settings = context.watch<SettingsProvider>();
    
    return MaterialApp(
      title: settings.appName,
      debugShowCheckedModeBanner: false,
      // We use your custom Soul Color for the whole theme!
      theme: AppTheme.getTerminalTheme(settings.soulColor),
      // Start the app on the Welcome screen.
      initialRoute: '/welcome',
      routes: {
        '/welcome': (context) => const StartScreen(),
        '/setup': (context) => const SetupScreen(),
        '/': (context) => const ConsoleScreen(),
      },
    );
  }
}
