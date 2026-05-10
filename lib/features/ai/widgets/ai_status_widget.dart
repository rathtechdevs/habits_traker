import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../models/neuro_core_state.dart';
import '../providers/neuro_core_provider.dart';
import 'neuro_orb_widget.dart';

/// 🟢 Dynamic Neon Status Badge for AppBar
class AIStatusWidget extends ConsumerWidget {
  const AIStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neuroState = ref.watch(neuroCoreProvider);
    final isConnected = neuroState.pythonCoreConnected;

    Color badgeColor = AppTheme.errorColor;
    String statusText = "CORE OFFLINE";
    
    if (isConnected) {
      badgeColor = AppTheme.vaporwavePrimary;
      statusText = neuroState.activeModel.isNotEmpty 
        ? "WINSY ${neuroState.activeModel.toUpperCase()}" 
        : "WINSY ONLINE";
    }

    return InkWell(
      onTap: () {
        // Tapping takes you to setup or re-inits (future scope, for now visual)
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: badgeColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: badgeColor.withOpacity(0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: badgeColor, blurRadius: 6, spreadRadius: 1),
                ],
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                  duration: 800.ms,
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.3, 1.3),
                ),
            const SizedBox(width: 8),
            Text(
              statusText.toUpperCase(),
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🪐 Cinema-Grade Full-Screen AI Core Boot Overlay
/// Covers viewport during Python startup until Handshake successful.
class AIInitializationOverlay extends ConsumerWidget {
  const AIInitializationOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neuroState = ref.watch(neuroCoreProvider);
    
    // If fully connected and ready, remove the blocking shroud instantly.
    if (neuroState.pythonCoreConnected && neuroState.assistantState != NeuroAssistantState.initializing) {
      return const SizedBox.shrink();
    }

    String progressMessage = "ESTABLISHING CORE PIPELINE CONNECTION...";
    bool showError = false;

    if (neuroState.assistantState == NeuroAssistantState.initializing) {
      progressMessage = "WARMING NEURAL ARCHITECTURES & CALIBRATING MIC...";
    } else if (neuroState.assistantState == NeuroAssistantState.error) {
      progressMessage = "CORE CONNECTION DETONATED OR FAILED.";
      showError = true;
    }

    if (showError) {
       return Container(
        color: const Color(0xFF0F041C).withOpacity(0.96),
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppTheme.errorColor, size: 64)
                  .animate()
                  .shake(duration: 800.ms),
              const SizedBox(height: 24),
              const Text(
                'CORE CONNECTION ERROR',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Ensure python.exe is reachable and 'python_ai_core/main.py' environment is built.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 32),
              // Removed legacy provider call to be cleaner and stick to the neuroCore flow.
            ],
          ),
        ),
      );
    }

    return Material(
      color: const Color(0xFF0F041C).withOpacity(0.98),
      child: Stack(
        children: [
          // 🌌 Cyber background grid elements (Subtle matrix texture simulation)
          Positioned.fill(
            child: Opacity(
              opacity: 0.04,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Colors.deepPurple, Colors.transparent],
                    radius: 0.8,
                  )
                ),
              ),
            ),
          ),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Utilizing the CINEMATIC UPGRADED NeuroOrbWidget directly here in loading config!
                // Reusing state ensures consistency!
                NeuroOrbWidget(
                  state: NeuroAssistantState.initializing, 
                  size: 120
                ),
                
                const SizedBox(height: 50),
                
                // High-tech pulse message
                Text(
                  progressMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.vaporwavePrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 1500.ms),
                
                const SizedBox(height: 16),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white10),
                    borderRadius: BorderRadius.circular(4)
                  ),
                  child: const Text(
                    'PROTOCOL: WIDE-AREA SURVEILLANCE LISTENING INIT',
                    style: TextStyle(
                      color: Colors.white24,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ).animate().fadeIn(delay: 1.seconds),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
