import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../viewmodels/ai_chat_viewmodel.dart';
import '../../../models/chat_message_model.dart';
import '../../../services/speech_service.dart';

class AIChatScreen extends ConsumerStatefulWidget {
  const AIChatScreen({super.key});

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isListening = false;

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _simulateVoiceInput() {
    setState(() => _isListening = true);
    
    // Simulate speech-to-text processing delay
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        final List<String> simulatedCommands = [
          "FRIDAY, audit my performance today.",
          "Give me a strict discipline review.",
          "What is my current procrastination score?",
          "How do I optimize my peak window today.",
        ];
        
        // Pick random command
        final randomCommand = (simulatedCommands..shuffle()).first;
        
        setState(() {
          _controller.text = randomCommand;
          _isListening = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.mic, color: AppTheme.vaporwavePrimary),
                const SizedBox(width: 8),
                Text('Transcribed: "$randomCommand"'),
              ],
            ),
            backgroundColor: const Color(0xFF1B0C2B),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _showVoiceSettings() {
    final speechService = SpeechService();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B0C2B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FRIDAY VOICE SETTINGS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const Divider(color: Colors.white12, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Read Responses Out Loud (TTS)',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Switch(
                        value: speechService.ttsEnabled,
                        activeColor: AppTheme.vaporwavePrimary,
                        onChanged: (val) {
                          setModalState(() {
                            speechService.ttsEnabled = val;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Voice Speed (Rate)',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Text(
                        '${speechService.speechRate.toStringAsFixed(2)}x',
                        style: const TextStyle(
                          color: AppTheme.vaporwaveSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: speechService.speechRate,
                    min: 0.5,
                    max: 2.0,
                    activeColor: AppTheme.vaporwavePrimary,
                    inactiveColor: Colors.white10,
                    onChanged: (val) {
                      setModalState(() {
                        speechService.speechRate = val;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Voice Pitch',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Text(
                        speechService.speechPitch.toStringAsFixed(2),
                        style: const TextStyle(
                          color: AppTheme.vaporwaveSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: speechService.speechPitch,
                    min: 0.5,
                    max: 2.0,
                    activeColor: AppTheme.vaporwavePrimary,
                    inactiveColor: Colors.white10,
                    onChanged: (val) {
                      setModalState(() {
                        speechService.speechPitch = val;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        speechService.speak("Voice calibration complete.");
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.vaporwavePrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'SAVE & TEST RECON',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(aiChatViewModelProvider);
    final chatNotifier = ref.read(aiChatViewModelProvider.notifier);

    // Scroll to bottom on new message or token
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    final personalities = ["Tony Stark", "Friendly", "Strict", "Motivational", "Professional"];

    return Scaffold(
      backgroundColor: const Color(0xFF0F041C), // Deep purple black
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.hub, color: AppTheme.vaporwavePrimary, size: 24),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FRIDAY CO-PILOT',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'VOICE INTELLIGENCE V1.0',
                  style: TextStyle(
                    fontSize: 9,
                    color: AppTheme.vaporwaveSecondary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.vaporwaveSecondary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white60),
            tooltip: 'Voice Settings',
            onPressed: () => _showVoiceSettings(),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white60),
            tooltip: 'Clear Chat',
            onPressed: () => chatNotifier.clearChat(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🎭 Personality Chip Selector Row
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: personalities.length,
              itemBuilder: (context, index) {
                final pers = personalities[index];
                final isSelected = chatState.activePersonality == pers;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      pers.toUpperCase(),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.black : Colors.white70,
                        letterSpacing: 0.8,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        chatNotifier.changePersonality(pers);
                      }
                    },
                    selectedColor: AppTheme.vaporwavePrimary,
                    backgroundColor: const Color(0xFF1B0C2B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected 
                            ? AppTheme.vaporwavePrimary 
                            : AppTheme.vaporwaveSecondary.withOpacity(0.2),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 🪐 Glowing AI Orb Widget
          if (chatState.messages.length <= 1)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer glowing ripple
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.vaporwaveSecondary.withOpacity(0.1), width: 2),
                          ),
                        ).animate(onPlay: (controller) => controller.repeat()).scale(
                          duration: 2.seconds,
                          begin: const Offset(0.8, 0.8),
                          end: const Offset(1.4, 1.4),
                        ).fadeOut(),
                        
                        // Middle breathing aura
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppTheme.vaporwaveSecondary.withOpacity(0.4),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ).animate(onPlay: (controller) => controller.repeat(reverse: true)).scale(
                          duration: 1200.ms,
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1.1, 1.1),
                        ),

                        // Core Orb
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF0F041C),
                            border: Border.all(
                              color: AppTheme.vaporwavePrimary,
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.vaporwavePrimary,
                                blurRadius: 15,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.psychology,
                            color: AppTheme.vaporwavePrimary,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'FRIDAY ASSISTANT CORE ACTIVE',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ).animate(onPlay: (controller) => controller.repeat(reverse: true)).shimmer(duration: 2.seconds),
                    const SizedBox(height: 6),
                    Text(
                      'MODE: ${chatState.activePersonality.toUpperCase()}',
                      style: const TextStyle(
                        color: AppTheme.vaporwaveSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            // Message List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                itemCount: chatState.messages.length,
                itemBuilder: (context, index) {
                  final message = chatState.messages[index];
                  final isUser = message.role == 'user';
                  final isSystem = message.role == 'system';

                  if (isSystem) {
                    return Center(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          message.content,
                          style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }

                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      decoration: BoxDecoration(
                        color: isUser
                            ? AppTheme.vaporwavePrimary.withOpacity(0.1)
                            : const Color(0xFF1B0C2B),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                          bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                        ),
                        border: Border.all(
                          color: isUser
                              ? AppTheme.vaporwavePrimary.withOpacity(0.3)
                              : AppTheme.vaporwaveSecondary.withOpacity(0.2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isUser
                                ? AppTheme.vaporwavePrimary.withOpacity(0.05)
                                : AppTheme.vaporwaveSecondary.withOpacity(0.02),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isUser ? "USER" : "FRIDAY",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                              color: isUser
                                  ? AppTheme.vaporwavePrimary
                                  : AppTheme.vaporwaveSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            message.content,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.1),
                  );
                },
              ),
            ),
          
          // Streaming / Listening active state panel
          if (chatState.isStreaming && chatState.messages.last.content.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppTheme.vaporwaveSecondary,
                      shape: BoxShape.circle,
                    ),
                  ).animate(onPlay: (controller) => controller.repeat()).scale(
                        duration: 600.ms,
                        begin: const Offset(0.5, 0.5),
                        end: const Offset(1.5, 1.5),
                      ),
                  const SizedBox(width: 8),
                  const Text(
                    "FRIDAY is composing...",
                    style: TextStyle(
                      color: AppTheme.vaporwaveSecondary,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            )
          else if (_isListening)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Microphone sine-wave visualizer simulation
                  ...List.generate(5, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 3,
                      height: 15,
                      decoration: const BoxDecoration(
                        color: AppTheme.vaporwavePrimary,
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                    ).animate(onPlay: (controller) => controller.repeat(reverse: true)).scaleY(
                      duration: Duration(milliseconds: 300 + (index * 100)),
                      begin: 0.3,
                      end: 1.5,
                    );
                  }),
                  const SizedBox(width: 12),
                  const Text(
                    "Listening to biometric vocal commands...",
                    style: TextStyle(
                      color: AppTheme.vaporwavePrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),

          // Input Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF150426),
              border: Border(
                top: BorderSide(
                  color: AppTheme.vaporwavePrimary.withOpacity(0.15),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                // Voice input microphone button
                InkWell(
                  onTap: _isListening ? null : _simulateVoiceInput,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _isListening ? AppTheme.vaporwavePrimary.withOpacity(0.2) : const Color(0xFF1E0A34),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _isListening ? AppTheme.vaporwavePrimary : AppTheme.vaporwavePrimary.withOpacity(0.2),
                      ),
                    ),
                    child: Icon(
                      Icons.mic,
                      color: _isListening ? AppTheme.vaporwavePrimary : Colors.white60,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E0A34),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: AppTheme.vaporwavePrimary.withOpacity(0.2),
                      ),
                    ),
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Transmit instruction to FRIDAY...",
                        hintStyle: TextStyle(color: Colors.white30, fontSize: 13),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          chatNotifier.sendMessage(value);
                          _controller.clear();
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () {
                    final text = _controller.text;
                    if (text.trim().isNotEmpty) {
                      chatNotifier.sendMessage(text);
                      _controller.clear();
                    }
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: AppTheme.vaporwavePrimary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.vaporwavePrimary,
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.send,
                      color: Colors.black,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
