import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../models/neuro_core_state.dart';
import '../providers/neuro_core_provider.dart';

/// Full cyberpunk AI Settings panel for model switching, personality,
/// language, and system configuration.
class AISettingsScreen extends ConsumerWidget {
  const AISettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(neuroCoreProvider);
    final notifier = ref.read(neuroCoreProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFF080015),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'AI CORE SETTINGS',
          style: TextStyle(
            color: AppTheme.vaporwavePrimary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white70),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── AI AGENT ROSTER (Premium Dashboard Header) ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildSectionHeader('ELITE AI ROSTER'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildAgentProfileCard(
                    name: 'WINSY',
                    role: 'PRIME MOTIVATOR',
                    power: 'Emotional Intelligence • Multilingual Support',
                    usage: 'Talk about your day, get habit motivation in Tamil/Tanglish.',
                    gradient: [Colors.cyanAccent, Colors.blue],
                    icon: Icons.auto_awesome,
                  ),
                  _buildAgentProfileCard(
                    name: '007',
                    role: 'OS OVERLORD',
                    power: 'Total App Autonomy • Command Protocol',
                    usage: 'Ask to create/delete tasks, switch screens, and execute app commands.',
                    gradient: [Colors.greenAccent, Colors.teal],
                    icon: Icons.security,
                  ),
                  _buildAgentProfileCard(
                    name: 'FRIDAY',
                    role: 'SMART THINKER',
                    power: 'Deep Reasoning • Advanced Logic',
                    usage: 'Perfect for solving problems, analyzing habits, and complex discussions.',
                    gradient: [Colors.purpleAccent, Colors.deepPurple],
                    icon: Icons.psychology,
                  ),
                  _buildAgentProfileCard(
                    name: '008',
                    role: 'SWIFT STRIKE',
                    power: 'Low-Latency Retrieval • Quick Responses',
                    usage: 'Best for short, lightning-fast queries without lag.',
                    gradient: [Colors.orangeAccent, Colors.deepOrange],
                    icon: Icons.bolt,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Connection Status ───────────────────
                  _buildSection(
                    'SYSTEM STATUS',
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: state.pythonCoreConnected ? Colors.greenAccent : Colors.redAccent,
                            boxShadow: [
                              BoxShadow(
                                color: (state.pythonCoreConnected ? Colors.greenAccent : Colors.redAccent).withOpacity(0.5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          state.pythonCoreConnected ? 'NEURAL CORE ONLINE' : 'NEURAL CORE OFFLINE',
                          style: TextStyle(
                            color: state.pythonCoreConnected ? Colors.greenAccent : Colors.redAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── AI Model Selection ─────────────────
                  _buildSection(
                    'ACTIVE AI MODEL',
                    child: Column(
                      children: [
                        _buildModelTile(
                          'WINSY',
                          'qwen2.5:3b',
                          'Multilingual • Tamil • Motivation',
                          Icons.auto_awesome,
                          Colors.cyanAccent,
                          state.activeModel == 'winsy',
                          () => notifier.switchModel('winsy'),
                        ),
                        _buildModelTile(
                          'FRIDAY',
                          'gemma3:4b',
                          'Smart Reasoning • Conversations',
                          Icons.psychology,
                          Colors.purpleAccent,
                          state.activeModel == 'friday',
                          () => notifier.switchModel('friday'),
                        ),
                        _buildModelTile(
                          '007',
                          'qwen2.5:3b',
                          'Elite Agentic Commander • App Control',
                          Icons.security,
                          Colors.greenAccent,
                          state.activeModel == '007',
                          () => notifier.switchModel('007'),
                        ),
                        _buildModelTile(
                          '008',
                          'phi',
                          'Lightweight • Quick Responses',
                          Icons.bolt,
                          Colors.orangeAccent,
                          state.activeModel == '008',
                          () => notifier.switchModel('008'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Personality Mode ───────────────────
                  _buildSection(
                    'PERSONALITY MODE',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildPersonalityChip('Master Mind', '🧠', state.personality, notifier),
                        _buildPersonalityChip('Friendly', '😊', state.personality, notifier),
                        _buildPersonalityChip('Strict', '🎖️', state.personality, notifier),
                        _buildPersonalityChip('Motivational', '🔥', state.personality, notifier),
                        _buildPersonalityChip('Professional', '💼', state.personality, notifier),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Language ───────────────────────────
                  _buildSection(
                    'RESPONSE LANGUAGE',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildLanguageChip(NeuroCoreLanguage.autoDetect, 'AUTO DETECT', state.language, notifier),
                        _buildLanguageChip(NeuroCoreLanguage.english, 'ENGLISH', state.language, notifier),
                        _buildLanguageChip(NeuroCoreLanguage.tamil, 'தமிழ்', state.language, notifier),
                        _buildLanguageChip(NeuroCoreLanguage.tanglish, 'TANGLISH', state.language, notifier),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Wake Words Reference ───────────────
                  _buildSection(
                    'WAKE WORD COMMANDS',
                    child: Column(
                      children: [
                        _buildWakeWordRow('"Activate Winsy"', 'Activates Prime Assistant'),
                        _buildWakeWordRow('"Activate 007"', 'Activates Elite Commander'),
                        _buildWakeWordRow('"Activate Friday"', 'Activates Smart Reasoner'),
                        _buildWakeWordRow('"Activate 008"', 'Activates Quick Response'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Continuous Listening Toggle ─────────
                  _buildSection(
                    'LISTENING MODE',
                    child: SwitchListTile(
                      title: const Text(
                        'Continuous Background Listening',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      subtitle: const Text(
                        'Keep microphone active for wake words',
                        style: TextStyle(color: Colors.white30, fontSize: 11),
                      ),
                      value: state.isContinuousListening,
                      onChanged: (_) => notifier.toggleContinuousListening(),
                      activeColor: AppTheme.vaporwavePrimary,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section Header Utility ──────────────────────────
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.vaporwavePrimary,
        fontSize: 10,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }

  // ── PREMIUM AGENT CARD BUILDER ─────────────────────
  Widget _buildAgentProfileCard({
    required String name,
    required String role,
    required String power,
    required String usage,
    required List<Color> gradient,
    required IconData icon,
  }) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            gradient[0].withOpacity(0.15),
            gradient[1].withOpacity(0.05),
          ],
        ),
        border: Border.all(color: gradient[0].withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background decorative mesh/icon
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                icon,
                size: 100,
                color: gradient[0].withOpacity(0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: gradient[0].withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          name,
                          style: TextStyle(
                            color: gradient[0],
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Icon(icon, color: gradient[0], size: 20),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    role,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    power,
                    style: TextStyle(
                      color: gradient[0].withOpacity(0.8),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Divider(color: Colors.white.withOpacity(0.1)),
                  Text(
                    usage,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.95, 0.95));
  }

  // ── Reusable section header ─────────────────────────
  Widget _buildSection(String title, {required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.vaporwavePrimary,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: child,
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.02);
  }

  // ── Model selection tile ────────────────────────────
  Widget _buildModelTile(
    String name,
    String model,
    String desc,
    IconData icon,
    Color color,
    bool isActive,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? color.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? color.withOpacity(0.5) : Colors.white10,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: isActive ? color : Colors.white30, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: isActive ? color : Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '$model — $desc',
                      style: const TextStyle(color: Colors.white30, fontSize: 10),
                    ),
                  ],
                ),
              ),
              if (isActive)
                Icon(Icons.check_circle, color: color, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  // ── Personality chip ────────────────────────────────
  Widget _buildPersonalityChip(
    String label,
    String emoji,
    String activePers,
    NeuroCoreViewModel notifier,
  ) {
    final isActive = activePers == label;
    return ActionChip(
      label: Text(
        '$emoji $label',
        style: TextStyle(
          color: isActive ? Colors.black : Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: isActive ? AppTheme.vaporwavePrimary : const Color(0xFF1B0C2B),
      side: BorderSide(
        color: isActive ? AppTheme.vaporwavePrimary : Colors.white10,
      ),
      onPressed: () => notifier.setPersonality(label),
    );
  }

  // ── Language chip ───────────────────────────────────
  Widget _buildLanguageChip(
    NeuroCoreLanguage lang,
    String label,
    NeuroCoreLanguage activeLang,
    NeuroCoreViewModel notifier,
  ) {
    final isActive = activeLang == lang;
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.black : Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: isActive ? AppTheme.vaporwaveSecondary : const Color(0xFF1B0C2B),
      side: BorderSide(
        color: isActive ? AppTheme.vaporwaveSecondary : Colors.white10,
      ),
      onPressed: () => notifier.changeLanguage(lang),
    );
  }

  // ── Wake word reference row ─────────────────────────
  Widget _buildWakeWordRow(String phrase, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.mic, color: Colors.white24, size: 14),
          const SizedBox(width: 8),
          Text(
            phrase,
            style: const TextStyle(
              color: AppTheme.vaporwavePrimary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(color: Colors.white30, fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
