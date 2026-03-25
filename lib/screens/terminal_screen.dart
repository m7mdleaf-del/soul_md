import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/soul_provider/soul_provider.dart';
import '../theme/app_theme.dart';
import '../models/log_entry.dart';
import 'package:garden_soul/widgets/typewriter_text.dart';
import 'dart:async';
import 'dart:math';

class AnimatedFaceAvatar extends StatefulWidget {
  final String face;
  final Color color;

  const AnimatedFaceAvatar({
    super.key,
    required this.face,
    required this.color,
  });

  @override
  State<AnimatedFaceAvatar> createState() => _AnimatedFaceAvatarState();
}

class _AnimatedFaceAvatarState extends State<AnimatedFaceAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(
      begin: 0.2,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          width: 50,
          margin: const EdgeInsets.only(right: 12),
          alignment: Alignment.topCenter,
          child: Text(
            widget.face,
            style: TextStyle(
              fontFamily: 'VT323',
              color: widget.color,
              fontSize: 22, // Slightly larger since the box is gone
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: widget.color.withOpacity(_glowAnimation.value * 0.9),
                  blurRadius: 8 + (_glowAnimation.value * 4),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final FocusNode _keyboardFocusNode =
      FocusNode(); // Dedicated and managed node
  bool _isBooting = true;
  List<String> _bootLogs = [];

  final List<String> _bootSequence = [
    '[    0.000000] Linux version 6.1.0-soul (android-build@google.com)',
    '[    0.000004] CPU: Enumerating hardware context...',
    '[    0.000009] CPU: System architecture detected.',
    '[    0.000012] Memory: 15.4GB / 16GB (88% Free)',
    '[    0.124501] Kernel Command Line: console=ttyMSM0 androidboot.hardware=qcom',
    '[    0.450123] Mounting /system (ext4)... OK',
    '[    0.891022] Initializing Soul_Terminal v1.0.4...',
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

  //! understand this how it works most of the othere code is like it how it connects
  void _handleSubmit() {
    final text = _controller.text;
    if (text.isNotEmpty) {
      context.read<SoulProvider>().processInput(text);
      _controller.clear();

      // Delay scrolling slightly to allow UI to exit edit mode if needed
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) _scrollToBottom();
      });

      // Ensure focus is kept after submit
      _focusNode.requestFocus();
    }
  }

  List<List<LogEntry>> _calculateGroups(List<LogEntry> logs) {
    if (logs.isEmpty) return [];
    List<List<LogEntry>> groups = [];
    List<LogEntry> currentGroup = [];

    for (var log in logs) {
      if (log.isUser) {
        if (currentGroup.isNotEmpty) {
          groups.add(List.from(currentGroup));
        }
        currentGroup = [log];
      } else {
        currentGroup.add(log);
      }
    }
    if (currentGroup.isNotEmpty) {
      groups.add(currentGroup);
    }
    return groups;
  }

  Widget _buildEditorView(SoulProvider provider) {
    return EditorView(provider: provider);
  }

  Widget _buildInteractionBlock(List<LogEntry> group, SoulProvider provider) {
    if (group.isEmpty) return const SizedBox.shrink();

    final hasUserLog = group.any((e) => e.isUser);
    final userLog = hasUserLog ? group.firstWhere((e) => e.isUser) : null;
    final responses = group
        .where((e) => userLog == null || e != userLog)
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF080808),
        border: Border.all(color: AppTheme.deepGrey, width: 0.5),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (userLog != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: const BoxDecoration(
                color: Color(0xFF121212),
                border: Border(
                  bottom: BorderSide(color: AppTheme.deepGrey, width: 0.5),
                ),
              ),
              child: Text(
                '${provider.userName}@${provider.appName}\$ ${userLog.content}',
                style: TextStyle(
                  fontFamily: 'VT323',
                  color: provider.soulColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (responses.isEmpty && userLog != null)
                  const SizedBox(height: 4),
                ...responses.map((entry) {
                  String text = entry.content;
                  bool isSoulEntry = !entry.isUser && entry.isSoul;
                  bool hasFace = false;

                  if (isSoulEntry && text.isNotEmpty) {
                    if (entry.id.isNotEmpty &&
                        !text.startsWith('---') &&
                        !text.contains('OS: Soul_Linux') &&
                        !text.contains('SOUL_EDITOR')) {
                      hasFace = true;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasFace)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: AnimatedFaceAvatar(
                              face: provider.currentFace,
                              color: provider.soulColor,
                            ),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              entry.isUser || entry.isAnimated || !entry.isSoul
                                  ? Text(
                                      text,
                                      style: TextStyle(
                                        fontFamily: 'VT323',
                                        color: AppTheme.lightGrey.withOpacity(
                                          0.9,
                                        ),
                                        fontSize: 20,
                                        height: 1.2,
                                      ),
                                    )
                                  : TypewriterText(
                                      text: text,
                                      onComplete: () => entry.isAnimated = true,
                                    ),
                              if (entry.id.isNotEmpty &&
                                  !entry.content.startsWith('---') &&
                                  !entry.content.contains('OS: Soul_Linux'))
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '[INTEGRITY: ${entry.integrity.toStringAsFixed(1)}%]',
                                    style: TextStyle(
                                      fontFamily: 'VT323',
                                      color: AppTheme.deepGrey.withOpacity(0.5),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SoulProvider>();
    final interactionGroups = _calculateGroups(provider.logs);

    return Scaffold(
      backgroundColor: AppTheme.black,
      body: SafeArea(
        child: provider.mode == TerminalMode.edit
            ? _buildEditorView(provider)
            : GestureDetector(
                onTap: () => _focusNode.requestFocus(),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.deepGrey, width: 1),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppTheme.deepGrey),
                          ),
                          color: Color(0xFF0A0A0A),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                children: [
                                  Text(
                                    '${provider.model} | ',
                                    style: TextStyle(
                                      fontFamily: 'ShareTechMono',
                                      color: provider.soulColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      'HW: ${provider.processor}',
                                      style: const TextStyle(
                                        fontFamily: 'ShareTechMono',
                                        color: AppTheme.grey,
                                        fontSize: 10,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'CPU: ${provider.cpuLoad} | TEMP: ${provider.temp}',
                              style: TextStyle(
                                fontFamily: 'ShareTechMono',
                                color: provider.soulColor,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Main Log Area
                      Expanded(
                        child: Container(
                          color: AppTheme.black,
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: _isBooting
                                ? _bootLogs.length
                                : interactionGroups.length + 1,
                            itemBuilder: (context, index) {
                              if (_isBooting) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    _bootLogs[index],
                                    style: const TextStyle(
                                      fontFamily: 'ShareTechMono',
                                      color: AppTheme.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                );
                              }

                              if (index == interactionGroups.length) {
                                if (provider.isProcessingAI) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      left: 16,
                                      bottom: 16,
                                    ),
                                    child: Text(
                                      '${provider.botName}: [SYNCING...] ^_~',
                                      style: TextStyle(
                                        fontFamily: 'VT323',
                                        color: provider.soulColor.withOpacity(
                                          0.5,
                                        ),
                                        fontSize: 18,
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }

                              return _buildInteractionBlock(
                                interactionGroups[index],
                                provider,
                              );
                            },
                          ),
                        ),
                      ),
                      // Input Area
                      if (!_isBooting)
                        KeyboardListener(
                          focusNode: _keyboardFocusNode,
                          onKeyEvent: (event) {
                            if (event is KeyDownEvent) {
                              if (event.logicalKey ==
                                  LogicalKeyboardKey.arrowLeft) {
                                final prev = context
                                    .read<SoulProvider>()
                                    .getPreviousHistory();
                                if (prev != null) {
                                  _controller.text = prev;
                                  _controller.selection =
                                      TextSelection.fromPosition(
                                        TextPosition(offset: prev.length),
                                      );
                                }
                              } else if (event.logicalKey ==
                                  LogicalKeyboardKey.arrowRight) {
                                final next = context
                                    .read<SoulProvider>()
                                    .getNextHistory();
                                if (next != null) {
                                  _controller.text = next;
                                  _controller.selection =
                                      TextSelection.fromPosition(
                                        TextPosition(offset: next.length),
                                      );
                                }
                              }
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: AppTheme.deepGrey),
                              ),
                              color: Color(0xFF0A0A0A),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '${provider.userName}@${provider.appName}:${provider.cwd}\$ ',
                                  style: TextStyle(
                                    fontFamily: 'VT323',
                                    color: provider.soulColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    focusNode: _focusNode,
                                    onChanged: (val) {
                                      if (val.isNotEmpty) {
                                        provider.clearGhostMessage();
                                      }
                                    },
                                    onSubmitted: (_) => _handleSubmit(),
                                    cursorColor: provider.soulColor,
                                    style: const TextStyle(
                                      fontFamily: 'VT323',
                                      color: AppTheme.lightGrey,
                                      fontSize: 18,
                                    ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      border: InputBorder.none,
                                      hintText: provider.ghostMessage,
                                      hintStyle: TextStyle(
                                        fontFamily: 'VT323',
                                        color: provider.soulColor.withOpacity(
                                          0.3,
                                        ),
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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

class EditorView extends StatefulWidget {
  final SoulProvider provider;

  const EditorView({super.key, required this.provider});

  @override
  State<EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<EditorView> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.provider.editingBuffer);
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF050505),
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SOUL_EDITOR v1.2',
                style: TextStyle(
                  fontFamily: 'ShareTechMono',
                  color: widget.provider.soulColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Type ":wq" or "done" to save.',
                style: TextStyle(
                  fontFamily: 'ShareTechMono',
                  color: widget.provider.soulColor.withOpacity(0.5),
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: null,
              expands: true,
              autofocus: true,
              onChanged: (val) {
                final trimmed = val.trimRight();
                if (trimmed.endsWith('\n:wq') ||
                    trimmed == ':wq' ||
                    trimmed.endsWith('\ndone') ||
                    trimmed == 'done' ||
                    trimmed.endsWith('\nsave') ||
                    trimmed == 'save') {
                  String newText = val;
                  if (trimmed.endsWith('\n:wq'))
                    newText = val.replaceAll(RegExp(r'\n:wq$'), '');
                  else if (trimmed == ':wq')
                    newText = '';
                  else if (trimmed.endsWith('\ndone'))
                    newText = val.replaceAll(RegExp(r'\ndone$'), '');
                  else if (trimmed == 'done')
                    newText = '';
                  else if (trimmed.endsWith('\nsave'))
                    newText = val.replaceAll(RegExp(r'\nsave$'), '');
                  else if (trimmed == 'save')
                    newText = '';

                  widget.provider.updateEditingBuffer(newText);
                  widget.provider.processInput('done');
                } else if (trimmed.endsWith('\n:q!') || trimmed == ':q!') {
                  widget.provider.processInput(':q!');
                } else {
                  widget.provider.updateEditingBuffer(val);
                }
              },
              style: const TextStyle(
                fontFamily: 'VT323',
                color: AppTheme.lightGrey,
                fontSize: 20,
                height: 1.4,
              ),
              cursorColor: widget.provider.soulColor,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
