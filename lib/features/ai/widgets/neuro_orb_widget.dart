import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/neuro_core_state.dart';
import '../providers/neuro_core_provider.dart';

/// 🌌 Ultimate Cinematographic Visual Engine for the AI Core Orb.
/// Natively processes all 12 states for distinct visual signatures!
class NeuroOrbWidget extends ConsumerWidget {
  final NeuroAssistantState state;
  final double size;

  const NeuroOrbWidget({
    super.key,
    required this.state,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🎙️ Tap into Real-time dynamic volume stream
    final volume = ref.watch(neuroCoreProvider.select((s) => s.currentVolume));
    
    // Calculate a dynamic physics scale based on real-time volume amplitude.
    // RMS levels usually hover 0-5000. We normalize to get a max boost of 30-40% extra expansion.
    final bool isActiveMic = (state == NeuroAssistantState.listening || state == NeuroAssistantState.wakeWordDetected);
    final double dynamicScale = isActiveMic ? (1.0 + (volume.clamp(0, 4000) / 4000 * 0.4)) : 1.0;

    Color coreColor;
    Color glowColor;
    IconData centerIcon;
    
    double scaleBegin = 0.96;
    double scaleEnd = 1.04;
    Duration pulseDuration = 2.seconds;
    Duration rotationDuration = 8.seconds;
    
    bool enableSpin = true;
    bool reverseScale = true;

    switch (state) {
      case NeuroAssistantState.offline:
        coreColor = Colors.grey.shade800;
        glowColor = Colors.black26;
        centerIcon = Icons.power_settings_new_rounded;
        enableSpin = false;
        scaleBegin = 0.98;
        scaleEnd = 1.0;
        break;

      case NeuroAssistantState.initializing:
        coreColor = Colors.deepPurpleAccent;
        glowColor = Colors.deepPurpleAccent.withOpacity(0.4);
        centerIcon = Icons.sync;
        pulseDuration = 800.ms;
        rotationDuration = 1.seconds;
        break;

      case NeuroAssistantState.lowPowerListening:
      case NeuroAssistantState.idle:
        coreColor = const Color(0xFF8A2BE2); // Vivid Purple
        glowColor = const Color(0xFF8A2BE2).withOpacity(0.3);
        centerIcon = state == NeuroAssistantState.lowPowerListening ? Icons.hearing_rounded : Icons.hub_rounded;
        scaleBegin = 0.97;
        scaleEnd = 1.03;
        rotationDuration = 10.seconds;
        break;

      case NeuroAssistantState.wakeWordDetected:
        coreColor = Colors.white;
        glowColor = Colors.cyanAccent.withOpacity(0.9);
        centerIcon = Icons.bolt_rounded;
        pulseDuration = 200.ms; // Rapid firing flash
        scaleBegin = 0.8;
        scaleEnd = 1.2;
        rotationDuration = 500.ms;
        break;

      case NeuroAssistantState.activatingAi:
        coreColor = AppTheme.vaporwavePrimary;
        glowColor = AppTheme.vaporwavePrimary.withOpacity(0.6);
        centerIcon = Icons.psychology_alt_rounded;
        rotationDuration = 1.seconds;
        pulseDuration = 400.ms;
        break;

      case NeuroAssistantState.listening:
        coreColor = AppTheme.vaporwavePrimary; // Cyan
        glowColor = AppTheme.vaporwavePrimary.withOpacity(0.7);
        centerIcon = Icons.mic_none_rounded;
        scaleBegin = 0.85;
        scaleEnd = 1.15;
        pulseDuration = 600.ms;
        rotationDuration = 3.seconds;
        break;

      case NeuroAssistantState.thinking:
        coreColor = const Color(0xFFFFD700); // Burning Gold
        glowColor = const Color(0xFFFFD700).withOpacity(0.6);
        centerIcon = Icons.psychology_rounded;
        scaleBegin = 0.93;
        scaleEnd = 1.07;
        pulseDuration = 400.ms;
        rotationDuration = 1500.ms; // Intensive compute spin
        break;

      case NeuroAssistantState.streamingResponse:
        coreColor = Colors.orangeAccent;
        glowColor = Colors.orangeAccent.withOpacity(0.5);
        centerIcon = Icons.cell_tower_rounded;
        pulseDuration = 400.ms;
        scaleBegin = 0.9;
        scaleEnd = 1.1;
        rotationDuration = 3.seconds;
        break;

      case NeuroAssistantState.speaking:
        coreColor = AppTheme.vaporwaveSecondary; // Electrifying Pink
        glowColor = AppTheme.vaporwaveSecondary.withOpacity(0.6);
        centerIcon = Icons.volume_up_rounded;
        scaleBegin = 0.88;
        scaleEnd = 1.12;
        pulseDuration = 800.ms;
        rotationDuration = 6.seconds;
        break;

      case NeuroAssistantState.cooldown:
        coreColor = Colors.blueGrey;
        glowColor = Colors.blueGrey.withOpacity(0.2);
        centerIcon = Icons.ac_unit_rounded;
        scaleBegin = 0.98;
        scaleEnd = 1.02;
        pulseDuration = 3.seconds;
        rotationDuration = 12.seconds;
        break;

      case NeuroAssistantState.error:
        coreColor = Colors.redAccent;
        glowColor = Colors.redAccent.withOpacity(0.8);
        centerIcon = Icons.warning_amber_rounded;
        pulseDuration = 300.ms;
        scaleBegin = 0.9;
        scaleEnd = 1.1;
        rotationDuration = 200.ms; // Frantic shake style rotation? We keep it constant spin but fast.
        break;
    }

    // 📡 MASTER RETURN GRID
    return AnimatedScale(
      scale: dynamicScale,
      duration: const Duration(milliseconds: 100), // Snappy, reactive timing
      curve: Curves.easeOutCubic,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 🌊 Sonic Ripple Ring (Exclusive to Listening/Speaking Phase)
          if(state == NeuroAssistantState.listening || state == NeuroAssistantState.speaking)
             Container(
              width: size + 80,
              height: size + 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: coreColor.withOpacity(0.3), width: 1),
              ),
            ).animate(onPlay: (c) => c.repeat()).scale(
                  duration: 1500.ms,
                  begin: const Offset(0.6, 0.6),
                  end: const Offset(1.4, 1.4),
                ).fadeOut(duration: 1500.ms),

          // 🌌 Outer Spectral Ring Layer 2 (Subtle Aura)
          Container(
            width: size + 60,
            height: size + 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: coreColor.withOpacity(0.05), width: 1),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                duration: pulseDuration * 2,
                begin: const Offset(0.95, 0.95),
                end: const Offset(1.05, 1.05),
              ).fadeIn(duration: 1.seconds),

          // 🌌 Outer Spectral Ring Layer 1
          Container(
            width: size + 36,
            height: size + 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: coreColor.withOpacity(0.18), width: 1.5),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: state == NeuroAssistantState.thinking)).scale(
                duration: pulseDuration * 1.5,
                begin: const Offset(0.9, 0.9),
                end: const Offset(1.1, 1.1),
              ),

          // 🎡 Kinetic Rotary Middleware Ring
          Container(
            width: size + 16,
            height: size + 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: coreColor.withOpacity(0.35), width: 2.5),
            ),
          ).animate(onPlay: (c) => c.repeat()).rotate(
                duration: rotationDuration,
                begin: 0.0,
                end: 1.0,
              ),

          // 🎡 Internal Precision Gear Ring (Dashed Line Simulation via paint if we had a custom painter, using concentric border for now)
          Container(
            width: size + 6,
            height: size + 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: glowColor.withOpacity(0.4),
                width: 1,
                style: BorderStyle.solid, // Flutter doesn't natively dash borders cleanly here easily without custom painter, concentric looks cool too.
              ),
            ),
          ).animate(onPlay: (c) => c.repeat()).rotate(
                duration: rotationDuration * 1.6,
                begin: 1.0,
                end: 0.0, // COUNTER ROTATE! Super cool engineering visual detail.
              ),

          // ⚛️ CORE NEURAL GLOW ORB
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(state == NeuroAssistantState.wakeWordDetected ? 0.9 : 0.6), 
                  coreColor, 
                  coreColor.withOpacity(0.2), 
                  Colors.transparent
                ],
                stops: const [0.0, 0.4, 0.75, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: glowColor,
                  blurRadius: 25,
                  spreadRadius: 4,
                ),
                if(state == NeuroAssistantState.thinking || state == NeuroAssistantState.wakeWordDetected)
                   BoxShadow(
                    color: Colors.white.withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
              ],
            ),
            child: Center(
              child: Icon(
                centerIcon,
                color: state == NeuroAssistantState.wakeWordDetected ? Colors.blueAccent.shade700 : Colors.white,
                size: size * 0.38,
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: reverseScale)).scale(
                duration: pulseDuration,
                begin: Offset(scaleBegin, scaleBegin),
                end: Offset(scaleEnd, scaleEnd),
              ),
        ],
      ),
     ),
    );
  }
}
