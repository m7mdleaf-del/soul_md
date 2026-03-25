import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:garden_soul/theme/app_theme.dart';
import 'package:garden_soul/providers/soul_provider/soul_provider.dart';
import 'dart:async';
import 'package:garden_soul/widgets/typewriter_text.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final List<String> _lines = [
    'Initializing Soul.md v1.0...',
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

  void _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    
    final provider = context.read<SoulProvider>();
    
    if (provider.isSetupComplete) {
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
      final provider = context.read<SoulProvider>();
      if (provider.isSetupComplete) {
        Navigator.of(context).pushReplacementNamed('/');
      } else {
        Navigator.of(context).pushReplacementNamed('/setup');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SoulProvider>();
    return Scaffold(
      backgroundColor: AppTheme.black,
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
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20, top: 20),
                    child: Image.asset(
                      'assets/models/logo.jpeg',
                      height: 150, // Slightly larger
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset('assets/models/logo.jpeg', width: 80, height: 80);
                      },
                    ),
                  ),
                ),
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
                            color: isSystem
                                ? AppTheme.accentAmber
                                : provider.soulColor,
                            fontSize: 18,
                            fontWeight: isSystem
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          showCursor: index == _visibleLines.length - 1,
                          speed: const Duration(milliseconds: 5),
                        ),
                      );
                    },
                  ),
                ),
                if (_canContinue)
                  Center(
                    child: Text(
                      '[ CLICK OR PRESS ANY KEY ]',
                      style: GoogleFonts.vt323(
                        color: provider.soulColor.withOpacity(0.5),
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
