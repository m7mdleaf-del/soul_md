import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:garden_soul/theme/app_theme.dart';
import 'dart:async';
import 'dart:math';

class TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final VoidCallback? onComplete;
  final bool showCursor;
  final Duration speed;

  const TypewriterText({
    super.key,
    required this.text,
    this.style,
    this.onComplete,
    this.showCursor = true,
    this.speed = const Duration(milliseconds: 30),
  });

  @override
  _TypewriterTextState createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  String _displayedText = "";
  bool _cursorVisible = true;
  Timer? _timer;
  Timer? _cursorTimer;

  @override
  void initState() {
    super.initState();
    _startAnimation();
    if (widget.showCursor) {
      _startCursorBlink();
    }
  }

  void _startCursorBlink() {
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 400), (timer) {
      if (mounted) {
        setState(() {
          _cursorVisible = !_cursorVisible;
        });
      }
    });
  }

  void _startAnimation() async {
    final random = Random();
    for (int i = 0; i < widget.text.length; i++) {
      if (!mounted) break;
      
      // Variable speed for a more organic "terminal" feel
      final delay = widget.speed.inMilliseconds + random.nextInt(20);
      await Future.delayed(Duration(milliseconds: delay));
      
      if (mounted) {
        setState(() {
          _displayedText += widget.text[i];
        });
      }
    }
    
    if (mounted) {
      _cursorTimer?.cancel();
      setState(() {
        _cursorVisible = false;
      });
      if (widget.onComplete != null) {
        widget.onComplete!();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cursorTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '$_displayedText${_cursorVisible && widget.showCursor ? "█" : ""}',
      style: widget.style ?? GoogleFonts.vt323(
        color: AppTheme.lightGrey,
        fontSize: 20,
        height: 1.2,
      ),
    );
  }
}
