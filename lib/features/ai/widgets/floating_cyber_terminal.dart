import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'cyber_terminal_widget.dart';
import '../providers/neuro_core_provider.dart';
import '../models/neuro_core_state.dart';

/// 🛸 HIGH-END FLOATING TERMINAL SYSTEM
/// Provides an advanced, OS-level movable and resizable window overlay.
class FloatingCyberTerminal extends StatefulWidget {
  const FloatingCyberTerminal({super.key});

  @override
  State<FloatingCyberTerminal> createState() => _FloatingCyberTerminalState();
}

class _FloatingCyberTerminalState extends State<FloatingCyberTerminal> {
  // Initial Window State Parameters
  Offset _position = const Offset(20, 80);
  double _width = 350;
  double _height = 250;
  bool _isMinimized = false;
  bool _isVisible = true; // Can be toggled if needed

  // Constraints for resizing/safety
  final double _minWidth = 200;
  final double _minHeight = 150;
  final double _maxWidth = 600;
  final double _maxHeight = 500;

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final screenSize = MediaQuery.of(context).size;

    // If minimized, just show a small, glowy draggable floating button icon
    if (_isMinimized) {
      return Positioned(
        left: _position.dx.clamp(0, screenSize.width - 50),
        top: _position.dy.clamp(0, screenSize.height - 50),
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _position += details.delta;
            });
          },
          child: InkWell(
            onTap: () => setState(() => _isMinimized = false),
            child: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: const Color(0xFF05000A),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.cyanAccent, width: 2),
                boxShadow: [
                  BoxShadow(color: Colors.cyanAccent.withOpacity(0.4), blurRadius: 10),
                ],
              ),
              child: const Icon(Icons.terminal, color: Colors.cyanAccent, size: 20),
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1.5.seconds),
        ),
      );
    }

    // The FULL RESIZABLE WINDOW
    return Positioned(
      left: _position.dx.clamp(0, screenSize.width - _width),
      top: _position.dy.clamp(0, screenSize.height - _height),
      child: Container(
        width: _width,
        height: _height,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Stack(
          children: [
            // 📟 CORE TERMINAL CONTENT
            Column(
              children: [
                // 🎛️ TOP DRAG & CONTROL BAR
                GestureDetector(
                  onPanUpdate: (details) {
                    setState(() {
                      _position += details.delta;
                    });
                  },
                  child: Container(
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.cyanAccent.withOpacity(0.1),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                      border: Border(bottom: BorderSide(color: Colors.cyanAccent.withOpacity(0.3))),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.terminal_sharp, color: Colors.cyanAccent, size: 14),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            "TERMINAL CONSOLE :: LIVE",
                            style: TextStyle(
                              color: Colors.cyanAccent,
                              fontFamily: "monospace",
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // 📌 PIN ICON
                        Consumer(
                          builder: (context, ref, child) {
                            final isPinned = ref.watch(neuroCoreProvider.select((s) => s.isTerminalPinned));
                            return IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: Icon(
                                isPinned ? Icons.push_pin : Icons.push_pin_outlined, 
                                color: isPinned ? Colors.orangeAccent : Colors.cyanAccent.withOpacity(0.6), 
                                size: 14
                              ),
                              onPressed: () => ref.read(neuroCoreProvider.notifier).toggleTerminalPin(),
                            );
                          }
                        ),
                        const SizedBox(width: 12),
                        // MINIMIZE ICON
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.remove, color: Colors.cyanAccent, size: 16),
                          onPressed: () => setState(() => _isMinimized = true),
                        ),
                        const SizedBox(width: 8),
                        // CLOSE ICON
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.close, color: Colors.redAccent, size: 16),
                          onPressed: () => setState(() => _isVisible = false),
                        ),
                      ],
                    ),
                  ),
                ),
                // 💬 DYNAMIC LIVE CHAT STREAM
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(10)),
                    child: Consumer(
                      builder: (context, ref, child) {
                        final state = ref.watch(neuroCoreProvider);
                        final cyan = const Color(0xFF00FFFF);
                        
                        return Container(
                          padding: const EdgeInsets.all(10),
                          color: Colors.black.withOpacity(0.6),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (state.currentTranscript.isNotEmpty) ...[
                                  _buildBubble("USER_CMD", state.currentTranscript, Colors.white70, cyan),
                                  const SizedBox(height: 8),
                                ],
                                if (state.lastAIResponse.isNotEmpty) ...[
                                  _buildBubble("${state.activeModel.toUpperCase()}_RSP", state.lastAIResponse, cyan, cyan),
                                ],
                                
                                if (state.currentTranscript.isEmpty && state.lastAIResponse.isEmpty)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 16),
                                      child: Text(
                                        "> STANDBY_MODE...",
                                        style: TextStyle(color: cyan.withOpacity(0.3), fontSize: 8, fontFamily: "monospace"),
                                      ),
                                    ),
                                  ).animate(onPlay: (c)=>c.repeat()).shimmer(duration: 2.seconds),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),

            // 📐 RESIZE HANDLE (Bottom Right Corner)
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    _width = (_width + details.delta.dx).clamp(_minWidth, _maxWidth);
                    _height = (_height + details.delta.dy).clamp(_minHeight, _maxHeight);
                  });
                },
                child: MouseRegion(
                  cursor: SystemMouseCursors.resizeDownRight,
                  child: Container(
                    width: 24,
                    height: 24,
                    color: Colors.transparent,
                    child: CustomPaint(
                      painter: ResizeHandlePainter(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🛡️ MINI MESSAGE BUBBLE RENDERER
  Widget _buildBubble(String label, String content, Color textColor, Color accent) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.05),
        border: Border(left: BorderSide(color: accent.withOpacity(0.5), width: 1.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: accent.withOpacity(0.7), fontSize: 7, fontWeight: FontWeight.bold, fontFamily: "monospace"),
          ),
          const SizedBox(height: 3),
          Text(
            content,
            style: TextStyle(color: textColor, fontSize: 11, height: 1.3, fontFamily: "monospace"),
          ),
        ],
      ),
    );
  }
}

class ResizeHandlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.cyanAccent.withOpacity(0.6)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    // Draw 3 small diagonal stripes for the handle aesthetic
    canvas.drawLine(Offset(size.width - 4, size.height - 12), Offset(size.width - 12, size.height - 4), paint);
    canvas.drawLine(Offset(size.width - 4, size.height - 8), Offset(size.width - 8, size.height - 4), paint);
    canvas.drawLine(Offset(size.width - 4, size.height - 4), Offset(size.width - 5, size.height - 4), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
