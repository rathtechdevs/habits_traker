import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/neuro_core_provider.dart';

/// 🖥️ Futuristic Cyberpunk Terminal.
/// Consumes real-time live logs streamed directly from the active Python process.
class CyberTerminalOverlay extends ConsumerStatefulWidget {
  final String targetModel;
  const CyberTerminalOverlay({super.key, required this.targetModel});

  @override
  ConsumerState<CyberTerminalOverlay> createState() => _CyberTerminalOverlayState();
}

class _CyberTerminalOverlayState extends ConsumerState<CyberTerminalOverlay> {
  final ScrollController _scroll = ScrollController();
  int _lastLogLength = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final liveLogs = ref.watch(neuroCoreProvider.select((s) => s.coreLogs));
    
    // Auto-scroll whenever length increases
    if (liveLogs.length != _lastLogLength) {
      _lastLogLength = liveLogs.length;
      _scrollToBottom();
    }

    return Container(
      color: const Color(0xFF05000A).withOpacity(0.97),
      padding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          // ☢️ Background Matrix Glow Effect
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.cyanAccent.withOpacity(0.03),
                    Colors.transparent
                  ]
                )
              ),
            ),
          ),
          
          Positioned.fill(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🚨 HEADER BAR
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: liveLogs.isNotEmpty ? Colors.greenAccent : Colors.redAccent, 
                      shape: BoxShape.circle
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "SYSTEM_LOG_FEED",
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontFamily: "monospace",
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ).animate(onPlay: (c)=>c.repeat()).shimmer(duration: 1.seconds),
              const Divider(color: Colors.cyanAccent, thickness: 0.5, height: 16),
              
              // 📟 REAL-TIME LOG VIEWER
              Expanded(
                child: liveLogs.isEmpty
                  ? const Center(
                      child: Text(
                        "> WAITING FOR KERNEL LINK...",
                        style: TextStyle(color: Colors.cyanAccent, fontFamily: "monospace", fontSize: 10),
                      ),
                    )
                  : ListView.builder(
                      controller: _scroll,
                      itemCount: liveLogs.length,
                      itemBuilder: (context, idx) {
                        final line = liveLogs[idx];
                        // Colorize errors dynamically
                        final isError = line.startsWith('[ERR]');
                        final displayColor = isError ? Colors.redAccent : Colors.cyanAccent;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Text(
                            line,
                            style: TextStyle(
                              color: displayColor.withOpacity(idx == liveLogs.length - 1 ? 1.0 : 0.7),
                              fontFamily: "monospace",
                              fontSize: 9,
                              height: 1.3
                            ),
                          ),
                        );
                      },
                    ),
              ),
              
              // ⌨️ Blinking Prompt
              Row(
                children: [
                  Text(
                    "> STDOUT_LISTENER_ACTIVE_",
                    style: TextStyle(color: Colors.cyanAccent.withOpacity(0.7), fontFamily: "monospace", fontSize: 9),
                  ),
                ],
              ).animate(onPlay: (c)=>c.repeat()).fadeOut(duration: 500.ms),
            ],
          ),
        ),
          
          // 📼 Retro CRT Scanline Overlay effect
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.2),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ).animate(onPlay: (c)=>c.repeat()).slideY(begin: -1.0, end: 1.0, duration: 3.seconds),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}
