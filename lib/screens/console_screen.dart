import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/terminal_provider.dart';
import '../providers/hardware_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../models/log_entry.dart'; // This is where we define what a single line in the terminal looks like.
import 'dart:async'; // We need this for the boot-up timer.
import 'dart:math'; // Randomness for the hacker aesthetic.

/// This is the main screen of your app - the Hacker Console!
/// I've renamed it from "TerminalScreen" to "ConsoleScreen" to be more direct.
class ConsoleScreen extends StatefulWidget {
  const ConsoleScreen({super.key});

  @override
  State<ConsoleScreen> createState() => _ConsoleScreenState();
}

class _ConsoleScreenState extends State<ConsoleScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final FocusNode _keyboardFocusNode = FocusNode(); 
  bool _isBooting = true;
  List<String> _bootLogs = [];

  // This is the cool boot text you see when the app starts.
  final List<String> _bootSequence = [
    '[    0.000000] Linux version 6.1.0-soul (android-build@google.com)',
    '[    0.000004] CPU: Enumerating hardware context...',
    '[    0.000009] CPU: System architecture detected.',
    '[    0.000012] Memory: 15.4GB / 16GB (88% Free)',
    '[    0.124501] Kernel Command Line: console=ttyMSM0',
    '[    0.450123] Mounting /system (ext4)... OK',
    '[    0.891022] Initializing Soul_Terminal v1.2...',
    '[    1.230114] Checking Neural Engine Integrity...',
    '[    1.560221] Neural Engine: [READY]',
    '[    2.100992] Connecting to LOCAL_SOUL_INTELLIGENCE...',
    '[    2.440211] BOOT COMPLETE. ACCESS GRANTED.',
  ];

  @override
  void initState() {
    super.initState();
    _runBootSequence();
  }

  /// This makes the boot logs appear one by one like a real computer booting up.
  void _runBootSequence() async {
    for (var log in _bootSequence) {
      await Future.delayed(Duration(milliseconds: 20 + Random().nextInt(80)));
      if (mounted) {
        setState(() {
          _bootLogs.add(log);
        });
        _scrollToBottom();
      }
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() {
        _isBooting = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSubmit() {
    final text = _controller.text;
    if (text.isNotEmpty) {
      final settings = context.read<SettingsProvider>();
      // We pass the settings to the terminal so it knows what names to use!
      context.read<TerminalProvider>().processInput(
        text, 
        botName: settings.botName,
        userName: settings.userName,
        appName: settings.appName,
      );
      _controller.clear();
      
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) _scrollToBottom();
      });
      
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    // We listen to all three providers here!
    final terminal = context.watch<TerminalProvider>();
    final hardware = context.watch<HardwareProvider>();
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: terminal.mode == TerminalMode.edit
            ? EditorView(terminal: terminal, settings: settings)
            : _buildTerminalView(terminal, hardware, settings),
      ),
    );
  }

  Widget _buildTerminalView(TerminalProvider terminal, HardwareProvider hardware, SettingsProvider settings) {
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.deepGrey, width: 1),
        ),
        child: Column(
          children: [
            // --- HEADER (The Hardware Dashboard) ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppTheme.deepGrey)),
                color: Color(0xFF0A0A0A),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      '${hardware.model} | HW: ${hardware.processor}',
                      style: TextStyle(
                        fontFamily: 'ShareTechMono',
                        color: settings.soulColor,
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'CPU: ${hardware.cpuLoad} | TEMP: ${hardware.temp}',
                    style: TextStyle(
                      fontFamily: 'ShareTechMono',
                      color: settings.soulColor,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

            // --- MAIN LOG AREA ---
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _isBooting ? _bootLogs.length : terminal.logs.length + (terminal.isProcessingAI ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isBooting) {
                    return Text(_bootLogs[index], style: const TextStyle(fontFamily: 'ShareTechMono', color: AppTheme.grey, fontSize: 12));
                  }
                  
                  if (index == terminal.logs.length) {
                    return Text('${settings.botName}: [SYNCING...] ^_~', style: TextStyle(fontFamily: 'VT323', color: settings.soulColor.withOpacity(0.5), fontSize: 18));
                  }

                  final log = terminal.logs[index];
                  return _buildLogEntry(log, settings);
                },
              ),
            ),

            // --- INPUT AREA ---
            if (!_isBooting)
              _buildInputArea(terminal, settings),
          ],
        ),
      ),
    );
  }

  Widget _buildLogEntry(LogEntry log, SettingsProvider settings) {
    final prefix = log.isUser ? '${settings.userName}@${settings.appName}\$ ' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            prefix,
            style: TextStyle(fontFamily: 'VT323', color: settings.soulColor, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              log.content,
              style: TextStyle(fontFamily: 'VT323', color: log.isUser ? AppTheme.lightGrey : AppTheme.lightGrey.withOpacity(0.9), fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(TerminalProvider terminal, SettingsProvider settings) {
    return KeyboardListener(
      focusNode: _keyboardFocusNode,
        onKeyEvent: (event) {
          if (event is KeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
              final prev = terminal.getPreviousHistory();
              if (prev != null) {
                _controller.text = prev;
                _controller.selection = TextSelection.fromPosition(TextPosition(offset: prev.length));
              }
            } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
              final next = terminal.getNextHistory();
              if (next != null) {
                _controller.text = next;
                _controller.selection = TextSelection.fromPosition(TextPosition(offset: next.length));
              }
            }
          }
        },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.deepGrey)),
          color: Color(0xFF0A0A0A),
        ),
        child: Row(
          children: [
            Text(
              '${settings.userName}@${settings.appName}:${terminal.cwd}\$ ',
              style: TextStyle(fontFamily: 'VT323', color: settings.soulColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onSubmitted: (_) => _handleSubmit(),
                cursorColor: settings.soulColor,
                style: const TextStyle(fontFamily: 'VT323', color: AppTheme.lightGrey, fontSize: 18),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  hintText: terminal.ghostMessage,
                  hintStyle: TextStyle(fontFamily: 'VT323', color: settings.soulColor.withOpacity(0.3), fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// This is the "Text Editor" view that opens when you use the 'edit' command.
class EditorView extends StatelessWidget {
  final TerminalProvider terminal;
  final SettingsProvider settings;

  const EditorView({super.key, required this.terminal, required this.settings});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF050505),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SOUL_EDITOR v1.2', style: TextStyle(fontFamily: 'ShareTechMono', color: settings.soulColor, fontSize: 12, fontWeight: FontWeight.bold)),
              Text('Type ":wq" to save and exit.', style: TextStyle(fontFamily: 'ShareTechMono', color: settings.soulColor.withOpacity(0.5), fontSize: 10)),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: terminal.editingBuffer),
              maxLines: null,
              expands: true,
              autofocus: true,
              onChanged: (val) => terminal.updateEditingBuffer(val),
              onSubmitted: (val) {
                if (val.trim() == ':wq') {
                  terminal.processInput('done', botName: settings.botName, userName: settings.userName, appName: settings.appName);
                }
              },
              style: const TextStyle(fontFamily: 'VT323', color: AppTheme.lightGrey, fontSize: 20),
              cursorColor: settings.soulColor,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }
}
