import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:garden_soul/providers/settings_provider.dart';
import 'package:garden_soul/providers/terminal_provider.dart';
import 'package:garden_soul/theme/app_theme.dart';

/// This is the "Onboarding" screen where you set your names and colors.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int _step = 0;
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  String _appName = '';
  String _userName = '';
  String _botName = '';
  Color _selectedColor = AppTheme.soulGreen;

  final List<Color> _availableColors = [
    AppTheme.soulGreen,
    AppTheme.accentAmber,
    AppTheme.accentCyan,
    Colors.purpleAccent,
    Colors.redAccent,
  ];

  /// This handles moving from one question to the next.
  void _nextStep() {
    final input = _controller.text.trim();
    // Don't let them skip unless it's the color step (which is click-based).
    if (input.isEmpty && _step != 2) return;

    setState(() {
      if (_step == 0) {
        _appName = input;
        _step++;
        _controller.clear();
      } else if (_step == 1) {
        _userName = input;
        _step++;
        _controller.clear();
      } else if (_step == 2) {
        _step++;
        _controller.clear();
      } else if (_step == 3) {
        _botName = input;
        _completeSetup();
      }
    });
  }

  /// Once all questions are answered, we save everything to the SettingsProvider.
  void _completeSetup() {
    final settings = context.read<SettingsProvider>();
    final terminal = context.read<TerminalProvider>();

    settings.updateSettings(
      appName: _appName,
      userName: _userName,
      soulColor: _selectedColor,
      botName: _botName,
      isSetupComplete: true,
    );

    // Also trigger an initial save to disk!
    terminal.saveState(
      appName: _appName,
      userName: _userName,
      soulColor: _selectedColor,
      botName: _botName,
      isSetupComplete: true,
    );

    Navigator.of(context).pushReplacementNamed('/');
  }

  @override
  Widget build(BuildContext context) {
    String question = '';
    String subtext = '';

    // Deciding which question to show based on the current step.
    switch (_step) {
      case 0:
        question = "What shall we call this environment?";
        subtext = "Example: garden_soul, void_node, nexus_01";
        break;
      case 1:
        question = "And who are you, seeker?";
        subtext = "Enter your primary username.";
        break;
      case 2:
        question = "Choose your neural frequency (Aesthetic).";
        subtext = "Select a primary terminal color.";
        break;
      case 3:
        question = "Finally, what name does your digital soul carry?";
        subtext = "The AI identity that mirrors your thoughts.";
        break;
    }

    bool isColorStep = _step == 2;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "NEURAL_INITIALIZATION_v1.2",
              style: GoogleFonts.vt323(color: AppTheme.grey, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Text(
              "STEP ${_step + 1}:",
              style: GoogleFonts.vt323(color: _selectedColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              question,
              style: GoogleFonts.vt323(color: AppTheme.lightGrey, fontSize: 28),
            ),
            Text(
              subtext,
              style: GoogleFonts.vt323(color: AppTheme.grey, fontSize: 16),
            ),
            const SizedBox(height: 40),
            
            // If it's the color step, show big colored boxes.
            if (isColorStep)
              Wrap(
                spacing: 20,
                children: _availableColors.map((color) {
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedColor = color);
                      _nextStep();
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: color,
                        border: Border.all(
                          color: _selectedColor == color ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              )
            // Otherwise, show a classic terminal input line.
            else
              Row(
                children: [
                  Text("> ", style: GoogleFonts.vt323(color: _selectedColor, fontSize: 24)),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      autofocus: true,
                      onSubmitted: (_) => _nextStep(),
                      style: GoogleFonts.vt323(color: AppTheme.lightGrey, fontSize: 24),
                      cursorColor: _selectedColor,
                      decoration: const InputDecoration(border: InputBorder.none),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            if (!isColorStep)
              Text(
                "PRESS ENTER TO CONFIRM",
                style: GoogleFonts.vt323(color: _selectedColor.withOpacity(0.3), fontSize: 14),
              ),
          ],
        ),
      ),
    );
  }
}
