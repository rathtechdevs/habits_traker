import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../models/ai_state.dart';
import '../providers/ai_provider.dart';

/// 🟢 Glow Status Badge for AppBar/Dashboard
class AIStatusWidget extends ConsumerWidget {
  const AIStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiState = ref.watch(aiProvider);
    final isOnline = aiState.status == NeuroCoreStatus.online;
    final isChecking = aiState.status == NeuroCoreStatus.checking ||
        aiState.status == NeuroCoreStatus.loadingModel ||
        aiState.status == NeuroCoreStatus.warmingUp;

    Color badgeColor = AppTheme.errorColor;
    String statusText = "NeuroCore Offline";
    IconData statusIcon = Icons.portable_wifi_off;

    if (isOnline) {
      badgeColor = AppTheme.vaporwavePrimary;
      statusText = "NeuroCore Online";
      statusIcon = Icons.online_prediction;
    } else if (isChecking) {
      badgeColor = AppTheme.vaporwaveSecondary;
      statusText = "Syncing Core...";
      statusIcon = Icons.sync_problem;
    }

    return InkWell(
      onTap: () {
        if (aiState.status == NeuroCoreStatus.offline) {
          ref.read(aiProvider.notifier).retry();
        }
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

/// 🪐 Full-Screen Cyberpunk AI Initialization Overlay
class AIInitializationOverlay extends ConsumerWidget {
  const AIInitializationOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiState = ref.watch(aiProvider);
    if (aiState.status == NeuroCoreStatus.online) return const SizedBox.shrink();

    String progressMessage = "INITIALIZING DISCIPLINE SENTINEL...";
    if (aiState.status == NeuroCoreStatus.loadingModel) {
      progressMessage = "SCANNING MESH & LOADING '${aiState.activeModel.toUpperCase()}' WEIGHTS...";
    } else if (aiState.status == NeuroCoreStatus.warmingUp) {
      progressMessage = "THERMAL WARMUP ACTIVE (VRAM INJECTION)...";
    } else if (aiState.status == NeuroCoreStatus.offline) {
      return Container(
        color: const Color(0xFF0F041C).withOpacity(0.95),
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.portable_wifi_off, color: AppTheme.errorColor, size: 64)
                  .animate()
                  .shake(duration: 800.ms),
              const SizedBox(height: 24),
              const Text(
                'NEUROCORE OFFLINE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                aiState.errorMessage ?? "Unable to detect local Ollama instance on port 11434.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => ref.read(aiProvider.notifier).retry(),
                icon: const Icon(Icons.refresh, color: Colors.black),
                label: const Text(
                  'RE-ENGAGE CORE LINK',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.vaporwavePrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Material(
      color: const Color(0xFF0F041C).withOpacity(0.98),
      child: Stack(
        children: [
          // Cyberpunk background grid elements
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: Image.network(
                'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=600',
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Revolving Holographic Circles
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.vaporwavePrimary.withOpacity(0.15), width: 3),
                      ),
                    ).animate(onPlay: (c) => c.repeat()).rotate(duration: 4.seconds),
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.vaporwaveSecondary.withOpacity(0.3), width: 2),
                      ),
                    ).animate(onPlay: (c) => c.repeat()).rotate(duration: 2.seconds, begin: 1.0, end: 0.0),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1B0C2B),
                        border: Border.all(color: AppTheme.vaporwavePrimary, width: 2.5),
                        boxShadow: [
                          BoxShadow(color: AppTheme.vaporwavePrimary, blurRadius: 15),
                        ],
                      ),
                      child: const Icon(Icons.hub, color: AppTheme.vaporwavePrimary, size: 28),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(duration: 1.seconds, begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1)),
                  ],
                ),
                
                const SizedBox(height: 40),
                
                // Pulsing diagnostic message
                Text(
                  progressMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.vaporwaveSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 1500.ms),
                
                const SizedBox(height: 12),
                
                const Text(
                  'SYSTEM HEALTH: 8GB RAM DEPLOYMENT MATCHED',
                  style: TextStyle(
                    color: Colors.white24,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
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
