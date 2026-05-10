import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../models/neuro_core_state.dart';
import '../providers/neuro_core_provider.dart';
import '../widgets/neuro_orb_widget.dart';
import '../widgets/cyber_terminal_widget.dart';

class NeuroCoreAssistantSheet extends ConsumerStatefulWidget {
  const NeuroCoreAssistantSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F041C),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => const Padding(
        padding: EdgeInsets.only(bottom: 0),
        child: NeuroCoreAssistantSheet(),
      ),
    );
  }

  @override
  ConsumerState<NeuroCoreAssistantSheet> createState() => _NeuroCoreAssistantSheetState();
}

class _NeuroCoreAssistantSheetState extends ConsumerState<NeuroCoreAssistantSheet> {
  final TextEditingController _promptController = TextEditingController();

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  /// Returns a human-readable status label from the current state
  String _statusLabel(NeuroAssistantState s) {
    return switch (s) {
      NeuroAssistantState.offline           => '⚫ OFFLINE',
      NeuroAssistantState.initializing      => '🔄 INITIALIZING...',
      NeuroAssistantState.idle              => '🟢 STANDBY',
      NeuroAssistantState.lowPowerListening => '👂 LISTENING (LOW POWER)',
      NeuroAssistantState.wakeWordDetected  => '⚡ WAKE WORD DETECTED',
      NeuroAssistantState.activatingAi      => '🧠 ACTIVATING AI...',
      NeuroAssistantState.listening         => '🎙️ LISTENING...',
      NeuroAssistantState.thinking          => '💭 THINKING...',
      NeuroAssistantState.streamingResponse => '📡 STREAMING...',
      NeuroAssistantState.speaking          => '🔊 SPEAKING',
      NeuroAssistantState.cooldown          => '❄️ COOLDOWN',
      NeuroAssistantState.error             => '🔴 ERROR',
    };
  }

  /// Maps the expanded state enum to the orb widget's simpler state
  // DEPRECATED: NeuroOrbWidget now natively supports ALL 12 STATES. Passing directly!

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(neuroCoreProvider);
    final notifier = ref.read(neuroCoreProvider.notifier);
    final isInputEnabled = state.assistantState == NeuroAssistantState.idle ||
        state.assistantState == NeuroAssistantState.lowPowerListening ||
        state.assistantState == NeuroAssistantState.cooldown;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: const Color(0xFF0F041C),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(color: AppTheme.vaporwaveSecondary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),

          // Connection indicator + Status label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: state.pythonCoreConnected ? Colors.greenAccent : Colors.redAccent,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    state.pythonCoreConnected ? 'CORE ONLINE' : 'CORE OFFLINE',
                    style: TextStyle(
                      color: state.pythonCoreConnected ? Colors.greenAccent : Colors.redAccent,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              Text(
                _statusLabel(state.assistantState),
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Active model chip
          if (state.activeModel.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.vaporwavePrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.vaporwavePrimary.withOpacity(0.3)),
              ),
              child: Text(
                '🧠 ${state.activeModel.toUpperCase()}',
                style: const TextStyle(
                  color: AppTheme.vaporwavePrimary,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),

          const SizedBox(height: 12),

          // 🌌 Master Viewport Interaction Grid
          Expanded(
            child: Center(
              child: NeuroOrbWidget(state: state.assistantState, size: 100),
            ),
          ),

          // Live Speech Transcript Log Panel
          if (state.currentTranscript.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PROMPT ANALYSIS:',
                    style: TextStyle(
                      color: AppTheme.vaporwavePrimary,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.currentTranscript,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ).animate().slideY(begin: 0.1, duration: 400.ms).fadeIn(),

          const SizedBox(height: 12),

          // AI streaming response display
          if (state.lastAIResponse.isNotEmpty)
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.vaporwaveSecondary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.vaporwaveSecondary.withOpacity(0.2)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.activeModel.isNotEmpty
                            ? '${state.activeModel.toUpperCase()} STREAM:'
                            : 'AI STREAM:',
                        style: const TextStyle(
                          color: AppTheme.vaporwaveSecondary,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.lastAIResponse,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate().slideY(begin: 0.1, duration: 400.ms).fadeIn(),
            ),

          const SizedBox(height: 16),

          // Text input field
          if (isInputEnabled)
            TextField(
              controller: _promptController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              onSubmitted: (text) {
                if (text.trim().isNotEmpty) {
                  notifier.sendTextQuery(text.trim());
                  _promptController.clear();
                }
              },
              decoration: InputDecoration(
                hintText: "Type custom query (e.g. Focus strategy)...",
                hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
                filled: true,
                fillColor: const Color(0xFF1B0C2B),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: AppTheme.vaporwavePrimary, size: 18),
                  onPressed: () {
                    final text = _promptController.text.trim();
                    if (text.isNotEmpty) {
                      notifier.sendTextQuery(text);
                      _promptController.clear();
                    }
                  },
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: AppTheme.vaporwavePrimary.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: AppTheme.vaporwavePrimary),
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Language switcher
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'VOICE LANG:',
                style: TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
              Row(
                children: [
                  _buildLangChip(NeuroCoreLanguage.english, 'EN', state.language),
                  const SizedBox(width: 4),
                  _buildLangChip(NeuroCoreLanguage.tamil, 'தமிழ்', state.language),
                  const SizedBox(width: 4),
                  _buildLangChip(NeuroCoreLanguage.tanglish, 'TAN', state.language),
                  const SizedBox(width: 4),
                  _buildLangChip(NeuroCoreLanguage.autoDetect, 'AUTO', state.language),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 16),

          // Send button
          if (isInputEnabled)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final text = _promptController.text.trim();
                  if (text.isEmpty) {
                    // 🚀 HARDWARE ACTIVATE: Tell Python to Open Mic Immediately!
                    ref.read(neuroCoreProvider.notifier).triggerManualWake();
                  } else {
                    ref.read(neuroCoreProvider.notifier).sendTextQuery(text);
                    _promptController.clear();
                  }
                },
                icon: const Icon(Icons.bolt, color: Colors.black, size: 16),
                label: const Text(
                  'ENGAGE WINSY CORE',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.vaporwavePrimary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLangChip(
    NeuroCoreLanguage target,
    String label,
    NeuroCoreLanguage active,
  ) {
    final isSelected = target == active;
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: isSelected ? Colors.black : Colors.white70, fontSize: 9, fontWeight: FontWeight.bold)),
      selected: isSelected,
      selectedColor: AppTheme.vaporwavePrimary,
      backgroundColor: const Color(0xFF1B0C2B),
      onSelected: (selected) {
        if (selected) ref.read(neuroCoreProvider.notifier).changeLanguage(target);
      },
    );
  }
}
