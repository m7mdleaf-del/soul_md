import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:garden_soul/providers/settings_provider.dart';
import 'dart:async';
import 'package:garden_soul/widgets/typewriter_text.dart';

/// This is the first screen you see when you open the app!
/// I've renamed it from "WelcomeScreen" to "StartScreen" to keep it simple.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  // These are the lines that "type out" on the screen.
  final List<String> _lines = [
    'Initializing Soul.md v1.2...',
    'Sector: Private_Local_Node',
    '',
    'Welcome to Soul.md.',
    'This is a secure space for your thoughts.',
    'No cloud. No tracking. Just your digital soul.',
    '',
    'Our local intelligence bot is active.',
    'It learns your persona and organizes your journals.',
    '',
    'SYSTEM MESSAGE:',
    '>>> NEURAL_LINK: INITIALIZING DEEP MEMORY SYNC...',
    '',
    '[ ACCESS GRANTED ]',
    '',
    'Press any key to enter terminal...',
  ];

  final List<String> _visibleLines = [];
  bool _canContinue = false;

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  /// This function makes the lines appear one by one with a cool delay.
  void _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    
    final settings = context.read<SettingsProvider>();
    
    // If you've already done the setup, skip straight to the console!
    if (settings.isSetupComplete) {
      Navigator.of(context).pushReplacementNamed('/');
      return;
    }

    for (int i = 0; i < _lines.length; i++) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) {
        setState(() {
          _visibleLines.add(_lines[i]);
        });
      }
    }
    await Future.delayed(const Duration(milliseconds: 1000));
    if (mounted) {
      setState(() => _canContinue = true);
    }
  }

  void _enterApp() {
    if (_canContinue) {
      final settings = context.read<SettingsProvider>();
      if (settings.isSetupComplete) {
        Navigator.of(context).pushReplacementNamed('/');
      } else {
        Navigator.of(context).pushReplacementNamed('/setup');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _enterApp,
        child: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            _enterApp();
            return KeyEventResult.handled;
          },
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- THE LOGO ---
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20, top: 20),
                    child: Image.asset(
                      'assets/models/logo.jpeg',
                      height: 150,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // If the image is missing, just show a placeholder box.
                        return Container(width: 80, height: 80, color: settings.soulColor);
                      },
                    ),
                  ),
                ),
                // --- THE TYPING TEXT ---
                Expanded(
                  child: ListView.builder(
                    itemCount: _visibleLines.length,
                    itemBuilder: (context, index) {
                      final isSystem = _visibleLines[index].startsWith('>>>');

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TypewriterText(
                          key: ValueKey(_visibleLines[index]),
                          text: _visibleLines[index],
                          style: GoogleFonts.vt323(
                            color: isSystem ? Colors.amber : settings.soulColor,
                            fontSize: 18,
                            fontWeight: isSystem ? FontWeight.bold : FontWeight.normal,
                          ),
                          showCursor: index == _visibleLines.length - 1,
                        ),
                      );
                    },
                  ),
                ),
                // --- FOOTER HINT ---
                if (_canContinue)
                  Center(
                    child: Text(
                      '[ CLICK OR PRESS ANY KEY TO CONTINUE ]',
                      style: GoogleFonts.vt323(
                        color: settings.soulColor.withOpacity(0.5),
                        fontSize: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
