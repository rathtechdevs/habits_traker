import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../viewmodels/cyber_dueling_viewmodel.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';

class CyberDuelingScreen extends ConsumerWidget {
  const CyberDuelingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duelState = ref.watch(cyberDuelingViewModelProvider);
    final duelNotifier = ref.read(cyberDuelingViewModelProvider.notifier);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F041C), // Deep purple black
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NEURAL MESH DUELING',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.white,
              ),
            ),
            Text(
              'HIVEMIND CORE V2.1',
              style: TextStyle(
                fontSize: 9,
                color: AppTheme.vaporwaveSecondary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.vaporwaveSecondary),
          onPressed: () {
            duelNotifier.resetDuel();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.token, color: AppTheme.vaporwavePrimary, size: 18),
                const SizedBox(width: 6),
                Text(
                  '${user?.credits ?? 0} N-CREDITS',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Expanded(
              child: _buildMainContent(context, duelState, duelNotifier),
            ),
            
            // Bottom control actions
            if (duelState.duelState == DuelState.idle)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => duelNotifier.startScanning(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.vaporwavePrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    shadowColor: AppTheme.vaporwavePrimary,
                    elevation: 10,
                  ),
                  child: const Text(
                    'SCAN LOCAL NEURAL NETWORK',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                ),
              )
            else if (duelState.duelState == DuelState.completed)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => duelNotifier.resetDuel(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.vaporwaveSecondary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'DISCONNECT NODE',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, CyberDuelState state, CyberDuelingViewModel notifier) {
    switch (state.duelState) {
      case DuelState.idle:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white10,
                  border: Border.all(color: AppTheme.vaporwavePrimary.withOpacity(0.3), width: 2),
                ),
                child: const Icon(Icons.wifi_tethering, color: AppTheme.vaporwavePrimary, size: 40),
              ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(duration: 1.seconds, begin: const Offset(0.95, 0.95), end: const Offset(1.05, 1.05)),
              const SizedBox(height: 24),
              const Text(
                'Wager Synaptic Credits on your own daily discipline. Win double if you complete your tasks before your peer opponent.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 32),
              
              // Wager Selector Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [50, 100, 200].map((amt) {
                  final isSelected = state.wager == amt;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ChoiceChip(
                      label: Text('$amt N-Credits', style: TextStyle(color: isSelected ? Colors.black : Colors.white70, fontWeight: FontWeight.bold)),
                      selected: isSelected,
                      selectedColor: AppTheme.vaporwavePrimary,
                      backgroundColor: const Color(0xFF1B0C2B),
                      onSelected: (selected) {
                        if (selected) notifier.setWager(amt);
                      },
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );

      case DuelState.scanning:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.vaporwavePrimary.withOpacity(0.2), width: 2),
                    ),
                  ).animate(onPlay: (c) => c.repeat()).scale(duration: 1500.ms, begin: const Offset(0.6, 0.6), end: const Offset(1.4, 1.4)).fadeOut(),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF1B0C2B),
                    ),
                    child: const Icon(Icons.radar, color: AppTheme.vaporwavePrimary, size: 32),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Text(
                'SEARCHING NEURAL LAN...',
                style: TextStyle(color: AppTheme.vaporwavePrimary, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 13),
              ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 1.seconds),
            ],
          ),
        );

      case DuelState.found:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified, color: AppTheme.vaporwaveSecondary, size: 48),
              const SizedBox(height: 16),
              const Text(
                'COMPETITOR DETECTED',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 16),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B0C2B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.vaporwaveSecondary.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      state.opponent?.name ?? 'UNKNOWN_RAIDER',
                      style: const TextStyle(color: AppTheme.vaporwaveSecondary, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'NODE LEVEL: ${state.opponent?.level ?? 1}',
                      style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ESTABLISHED WAGER: ${state.wager} N-CREDITS',
                      style: const TextStyle(color: AppTheme.vaporwavePrimary, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: () => notifier.startDuel(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.vaporwaveSecondary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('ENGAGE DUEL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
        );

      case DuelState.active:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Player Progress Bar (Cyan)
              _buildProgressRow(
                title: 'YOUR NEURAL CORE',
                progress: state.playerProgress,
                color: AppTheme.vaporwavePrimary,
              ),
              const SizedBox(height: 32),
              
              // Opponent Progress Bar (Magenta)
              _buildProgressRow(
                title: state.opponent?.name ?? 'OPPONENT',
                progress: state.opponent?.progress ?? 0.0,
                color: AppTheme.vaporwaveSecondary,
              ),
              
              const SizedBox(height: 48),
              
              // Helper Button to easily test progressing/winning the duel!
              TextButton.icon(
                onPressed: () {
                  final nextProgress = state.playerProgress + 0.25;
                  notifier.updatePlayerProgress(nextProgress > 1.0 ? 1.0 : nextProgress);
                },
                icon: const Icon(Icons.bolt, color: AppTheme.vaporwavePrimary),
                label: const Text(
                  'SIMULATE COMPLETING HABIT (+25%)',
                  style: TextStyle(color: AppTheme.vaporwavePrimary, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ],
          ),
        );

      case DuelState.completed:
        final isVictory = state.resultMessage?.contains('VICTORY') ?? false;
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isVictory ? Icons.emoji_events : Icons.heart_broken,
                color: isVictory ? AppTheme.vaporwavePrimary : AppTheme.errorColor,
                size: 72,
              ).animate().scale(duration: 400.ms).shake(duration: 400.ms),
              const SizedBox(height: 24),
              Text(
                state.resultMessage ?? 'DUEL RESOLVED',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, height: 1.4),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildProgressRow({required String title, required double progress, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
            Text('${(progress * 100).toInt()}%', style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
