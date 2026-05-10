import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../models/neuro_core_state.dart';
import '../providers/neuro_core_provider.dart';
import '../widgets/cyber_terminal_widget.dart';
import '../widgets/floating_cyber_terminal.dart';
import 'dart:async';

/// 🌌 THE ULTIMATE FULL-SCREEN HOLOGRAPHIC HUD
/// Completely transparent, rendering complex vector arcs & circuits like the requested image.
class NeuroCoreAssistantHUD extends ConsumerStatefulWidget {
  const NeuroCoreAssistantHUD({super.key});

  /// Launches the holographic UI via transparent general dialog instead of a sheet.
  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "AI_HUD",
      barrierColor: Colors.black.withOpacity(0.6), // Semi-transparent overlay base
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return const NeuroCoreAssistantHUD();
      },
    );
  }

  @override
  ConsumerState<NeuroCoreAssistantHUD> createState() => _NeuroCoreAssistantHUDState();
}

class _NeuroCoreAssistantHUDState extends ConsumerState<NeuroCoreAssistantHUD> with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  final TextEditingController _textController = TextEditingController();
  late Timer _timer;
  String _timeString = "";
  String _dateString = "";

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) => _updateTime());
  }

  void _updateTime() {
    final now = DateTime.now();
    if (mounted) {
      setState(() {
        _timeString = "${now.hour.toString().padLeft(2,'0')}:${now.minute.toString().padLeft(2,'0')}:${now.second.toString().padLeft(2,'0')}";
        _dateString = "${now.day}/${now.month}/${now.year}";
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _rotationController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(neuroCoreProvider);
    final notifier = ref.read(neuroCoreProvider.notifier);
    final isInputEnabled = state.assistantState != NeuroAssistantState.listening && 
                           state.assistantState != NeuroAssistantState.thinking;

    final isAgent007 = state.activeModel.contains("007");
    final cyan = const Color(0xFF00FFFF); // Global static cyan back again!
    final coreColor = isAgent007 ? Colors.orangeAccent : cyan; // ONLY for central items

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () => Navigator.pop(context), // 🚪 TAP ANYWHERE OUTSIDE TO CLOSE!
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: GestureDetector(
            onTap: () {}, // 🛡️ PREVENT CLICKS INSIDE FROM CLOSING
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85, // 📏 GUARANTEED STABLE WIDTH
              height: MediaQuery.of(context).size.height * 0.78, // 📏 GUARANTEED STABLE HEIGHT
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85), // Darker core background
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cyan.withOpacity(0.4), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: cyan.withOpacity(0.15),
                    blurRadius: 40,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
          // 🎛️ HOLOGRAPHIC BACKGROUND LAYER (The Circles & Lines from image)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _rotationController,
              builder: (context, child) {
                return CustomPaint(
                  painter: HudPainter(
                    rotation: _rotationController.value,
                    systemState: state.assistantState,
                    activeModel: state.activeModel,
                  ),
                );
              },
            ),
          ),

          // 📦 TOP DECORATIONS (BARCODES / CLOCK)
          Positioned(
            top: 30,
            left: 30,
            child: _buildHeaderStats(cyan),
          ),
          Positioned(
            top: 30,
            right: 30,
            child: _buildSystemStats(cyan, state),
          ),

          // 📟 BOTTOM-LEFT EMBEDDED TERMINAL LOGS
          Positioned(
            bottom: 110,
            left: 30,
            child: Container(
              width: 180,
              height: 140,
              decoration: BoxDecoration(
                border: Border.all(color: cyan.withOpacity(0.3), width: 0.5),
                color: Colors.black.withOpacity(0.4),
              ),
              child: ClipRRect(
                child: const CyberTerminalOverlay(targetModel: ""),
              ),
            ),
          ),

          // 🛸 CENTRAL AI CORE & CONTENT OVERLAY
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 6),

                  // 🌀 CORE GLOW EFFECT (CENTRAL HUD)
                  SizedBox(
                    height: 190,
                    width: 190,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Center Status Icon
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: coreColor.withOpacity(0.2),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Icon(
                              _getIconForState(state.assistantState),
                              color: coreColor,
                              size: 40,
                            ),
                          ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                                duration: 800.ms,
                                begin: const Offset(0.9, 0.9),
                                end: const Offset(1.1, 1.1),
                              ),
                          
                          // Floating Label inside core
                          Positioned(
                            bottom: 40,
                            child: Text(
                              state.activeModel.toUpperCase(),
                              style: TextStyle(
                                color: coreColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🔊 STATUS LABEL
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: coreColor.withOpacity(0.5), width: 0.5),
                      color: coreColor.withOpacity(0.05),
                    ),
                    child: Text(
                      _statusLabel(state.assistantState),
                      style: TextStyle(
                        color: coreColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        fontFamily: "monospace",
                      ),
                    ),
                  ).animate().shimmer(duration: 2.seconds),

                  const SizedBox(height: 6),

                  // 📊 FREQUENCY VISUALIZER (Only when active/listening)
                  if (state.assistantState == NeuroAssistantState.listening || state.assistantState == NeuroAssistantState.speaking)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _buildFrequencyBars(cyan),
                    ),

                  const SizedBox(height: 16),
                  // (NOTE: Text Stream has been moved into the draggable FloatingCyberTerminal included below in stack)

                  const SizedBox(height: 24),

                  // ⌨️ ACTION LAYER (TEXT INPUT & ACTIVATION)
                  if (isInputEnabled)
                    Row(
                      children: [
                        Expanded(
                          child: _buildTechTextField(cyan),
                        ),
                        const SizedBox(width: 12),
                        _buildNeonCircularBtn(
                          icon: Icons.bolt,
                          onTap: () {
                            final txt = _textController.text.trim();
                            if (txt.isNotEmpty) {
                              notifier.sendTextQuery(txt);
                              _textController.clear();
                            } else {
                              notifier.triggerManualWake();
                            }
                          },
                          cyan: cyan,
                        ),
                      ],
                    ).animate().fadeIn(delay: 300.ms),
                  
                  // Close Button at Bottom
                  const SizedBox(height: 20),
                  GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              "[ DISENGAGE_SYSTEM ]",
                              style: TextStyle(
                                color: Colors.redAccent.withOpacity(0.6),
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                ],
              ),
            ),
          ),
        ),

                    // 🛸 INJECTING THE DRAGGABLE, RESIZABLE, MOVABLE CHAT DIRECTLY INSIDE THIS HUD VIEW!
                    const FloatingCyberTerminal(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────
  // UI HELPERS
  // ────────────────────────────────────────────────────

  Widget _buildTechTextField(Color cyan) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        border: Border.all(color: cyan.withOpacity(0.3)),
      ),
      child: TextField(
        controller: _textController,
        style: TextStyle(color: cyan, fontSize: 13, fontFamily: "monospace"),
        onSubmitted: (val) {
          if (val.trim().isNotEmpty) {
            ref.read(neuroCoreProvider.notifier).sendTextQuery(val.trim());
            _textController.clear();
          }
        },
        decoration: InputDecoration(
          hintText: "EXECUTE_COMMAND>>",
          hintStyle: TextStyle(color: cyan.withOpacity(0.3), fontSize: 12),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildNeonCircularBtn({required IconData icon, required VoidCallback onTap, required Color cyan}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: cyan, width: 1),
          color: cyan.withOpacity(0.1),
          boxShadow: [
            BoxShadow(color: cyan.withOpacity(0.2), blurRadius: 10),
          ],
        ),
        child: Icon(icon, color: cyan, size: 20),
      ),
    );
  }

  Widget _buildFloatingTextPanel({
    required String title,
    required String content,
    required Color color,
    required IconData icon,
    bool isFlexible = false,
  }) {
    final child = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        border: Border(
          left: BorderSide(color: color, width: 2),
          top: BorderSide(color: color.withOpacity(0.2), width: 0.5),
          right: BorderSide(color: color.withOpacity(0.2), width: 0.5),
          bottom: BorderSide(color: color.withOpacity(0.2), width: 0.5),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 12),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    fontFamily: "monospace",
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white10, height: 12),
            Text(
              content,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.4,
                fontFamily: "monospace",
              ),
            ),
          ],
        ),
      ),
    );

    return isFlexible ? child : child;
  }

  Widget _buildHeaderStats(Color cyan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("MATRIX_REALTIME", style: TextStyle(color: cyan.withOpacity(0.5), fontSize: 7, fontFamily: "monospace")),
        const SizedBox(height: 2),
        Text(
          _timeString,
          style: TextStyle(color: cyan, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: "monospace", letterSpacing: 2),
        ),
        Text(
          _dateString,
          style: TextStyle(color: cyan.withOpacity(0.7), fontSize: 9, fontFamily: "monospace"),
        ),
        const SizedBox(height: 8),
        _buildScannerBlock(cyan),
      ],
    );
  }

  Widget _buildFrequencyBars(Color cyan) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(20, (i) {
        final height = 5 + math.Random().nextDouble() * 30;
        return Container(
          width: 3,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: cyan,
            borderRadius: BorderRadius.circular(1),
            boxShadow: [BoxShadow(color: cyan, blurRadius: 5)],
          ),
        ).animate(onPlay: (c)=>c.repeat(reverse: true)).scaleY(
          duration: Duration(milliseconds: 300 + math.Random().nextInt(400)),
          begin: 0.2,
          end: 1.5
        );
      }),
    );
  }

  Widget _buildScannerBlock(Color cyan) {
    return Row(
      children: List.generate(
        10,
        (i) => Container(
          width: 2,
          height: (8 + math.Random().nextInt(15)).toDouble(),
          margin: const EdgeInsets.only(right: 2),
          color: cyan.withOpacity(0.6),
        ).animate(onPlay: (c)=>c.repeat(reverse:true)).scaleY(duration: 500.ms, begin: 0.5),
      ),
    );
  }

  Widget _buildSystemStats(Color cyan, NeuroCoreState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text("JARVIS_HUD_OS", style: TextStyle(color: cyan, fontSize: 9, fontWeight: FontWeight.bold, fontFamily: "monospace", letterSpacing: 1)),
        const SizedBox(height: 6),
        _statLine("AI_ENGINE", state.activeModel.isNotEmpty ? state.activeModel.toUpperCase() : "WAITING", cyan),
        _statLine("VELOCITY", "32.4 T/s", cyan),
        _statLine("NET_FREQ", "44.1KHZ", cyan),
        _statLine("LATENCY", "18ms", cyan),
      ],
    );
  }

  Widget _statLine(String l, String v, Color c) => Text("$l >> $v", style: TextStyle(color: c.withOpacity(0.7), fontSize: 8, fontFamily: "monospace"));

  IconData _getIconForState(NeuroAssistantState s) {
    return switch (s) {
      NeuroAssistantState.listening => Icons.mic,
      NeuroAssistantState.thinking => Icons.psychology,
      NeuroAssistantState.speaking => Icons.volume_up,
      _ => Icons.hub,
    };
  }

  String _statusLabel(NeuroAssistantState s) {
    return switch (s) {
      NeuroAssistantState.offline => 'OFFLINE',
      NeuroAssistantState.idle => 'STANDBY',
      NeuroAssistantState.listening => 'LISTENING_STREAM',
      NeuroAssistantState.thinking => 'PROCESSING_MATRIX',
      NeuroAssistantState.streamingResponse => 'SYNCING_FEED',
      NeuroAssistantState.speaking => 'AUDIO_EMISSION',
      NeuroAssistantState.error => 'CRITICAL_ERR',
      _ => 'READY',
    };
  }
}

// 🎨 CUSTOM PAINTER: REPLICATING THE SCI-FI CIRCULAR HUD FROM THE IMAGE
class HudPainter extends CustomPainter {
  final double rotation;
  final NeuroAssistantState systemState;
  final String activeModel;

  HudPainter({required this.rotation, required this.systemState, required this.activeModel});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 40); // Central Core Pos
    
    final is007 = activeModel.contains("007");
    final cyan = const Color(0xFF00FFFF); // Global static
    final accentColor = is007 ? Colors.orangeAccent : cyan; // Dynamic only for inside core!
    
    final paintLineCyan = Paint()
      ..color = cyan.withOpacity(0.15)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    final paintThickCyan = Paint()
      ..color = cyan.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final paintLineAccent = Paint()
      ..color = accentColor.withOpacity(0.2)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    final paintThickAccent = Paint()
      ..color = accentColor.withOpacity(0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // 🌐 UNIVERSAL FRAME (Outer Corners) - ALWAYS CYAN!
    final framePath = Path()
      ..moveTo(20, 80)
      ..lineTo(20, 40)
      ..lineTo(60, 40)
      ..moveTo(size.width - 60, 40)
      ..lineTo(size.width - 20, 40)
      ..lineTo(size.width - 20, 80)
      ..moveTo(20, size.height - 80)
      ..lineTo(20, size.height - 40)
      ..lineTo(60, size.height - 40)
      ..moveTo(size.width - 60, size.height - 40)
      ..lineTo(size.width - 20, size.height - 40)
      ..lineTo(size.width - 20, size.height - 80);
    canvas.drawPath(framePath, paintThickCyan);

    if (is007) {
      // 🌌 MODE: AGENT AI-007 QUANTUM ATOM OVERLAY
      
      // 1. Draw Dynamic Resonance Wave across the HUD (Horizontal energy stream from user's pic)
      final wavePaint = Paint()
        ..color = accentColor.withOpacity(0.3)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      
      final wavePath = Path();
      for (double i = 0; i < size.width; i += 1) {
        final normalizedX = (i / size.width) * 4 * math.pi;
        final fade = math.pow(math.sin(i / size.width * math.pi), 2); // Fades out at edges
        final dy = center.dy + math.sin(normalizedX + rotation * 10) * 15 * fade;
        
        if (i == 0) wavePath.moveTo(i, dy);
        else wavePath.lineTo(i, dy);
      }
      canvas.drawPath(wavePath, wavePaint);

      // 2. Static Outer Atom Shell
      canvas.drawCircle(center, 130, paintLineAccent);
      
      // 3. The Core Reactor Glow
      canvas.drawCircle(center, 35, Paint()..color = accentColor.withOpacity(0.15)..style = PaintingStyle.fill);
      
      // 4. DRAW QUANTUM ORBITALS (The 3 interlocking Ellipses)
      final orbitAngles = [0.0, 60.0, 120.0];
      
      for (var angleDeg in orbitAngles) {
        canvas.save();
        canvas.translate(center.dx, center.dy);
        // Each ellipse rotates at a specific fixed offset, then slowly rotates overall
        canvas.rotate(angleDeg * math.pi / 180 + (rotation * 0.5 * math.pi)); 
        
        // Draw Oval Path
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 240, height: 70), paintThickAccent);
        
        // Draw Moving Electron/Particle along the orbit path
        final particleProgress = (rotation * 6) % (2 * math.pi); // Rapid traversal
        final px = 120 * math.cos(particleProgress);
        final py = 35 * math.sin(particleProgress);
        
        // Glow dot for electron
        canvas.drawCircle(Offset(px, py), 4, Paint()..color = accentColor..style = PaintingStyle.fill);
        // Outer trace for electron
        canvas.drawCircle(Offset(px, py), 7, Paint()..color = accentColor.withOpacity(0.3)..style = PaintingStyle.fill);
        
        canvas.restore();
      }
      
      // 5. Draw auxiliary floating quantum dots
      for(int i=0; i<8; i++) {
        final angle = (i * 45) * math.pi / 180 + (rotation * -1 * math.pi);
        final dist = 80 + math.sin(rotation * 5 + i) * 10;
        final dx = center.dx + math.cos(angle) * dist;
        final dy = center.dy + math.sin(angle) * dist;
        canvas.drawCircle(Offset(dx, dy), 2, Paint()..color = Colors.white.withOpacity(0.6)..style = PaintingStyle.fill);
      }

    } else {
      // 📡 MODE: STANDARD RADAR CIRCUITS (For regular modes)
      
      // 2. Central Core Circular HUD (concentric rotating circles)
      canvas.drawCircle(center, 120, paintLineAccent); // Outer static circle
      
      // Rotating Arc 1
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(rotation * 2 * math.pi);
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: 105), 0, math.pi / 2, false, paintThickAccent);
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: 105), math.pi, math.pi / 2, false, paintThickAccent);
      canvas.restore();

      // Rotating Arc 2 (Counter-clockwise & Thinner)
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-rotation * 4 * math.pi);
      final dashPaint = Paint()
        ..color = accentColor.withOpacity(0.5)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      
      // Draw small ticks around radius 90
      for (int i = 0; i < 36; i++) {
        final angle = (i * 10) * math.pi / 180;
        final p1 = Offset(85 * math.cos(angle), 85 * math.sin(angle));
        final p2 = Offset(95 * math.cos(angle), 95 * math.sin(angle));
        if (i % 2 == 0) canvas.drawLine(p1, p2, dashPaint);
      }
      canvas.restore();

      // 3. The Top-Left Radar Sub-HUD from image
      final tlCenter = const Offset(70, 150);
      canvas.drawCircle(tlCenter, 35, paintLineCyan);
      canvas.save();
      canvas.translate(tlCenter.dx, tlCenter.dy);
      canvas.rotate(rotation * math.pi);
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: 30), 0, math.pi / 1.5, false, paintThickCyan);
      canvas.restore();

      // 4. Connecting Circuit Lines
      final circuitPath = Path()
        ..moveTo(tlCenter.dx + 35, tlCenter.dy)
        ..lineTo(center.dx - 90, tlCenter.dy)
        ..lineTo(center.dx - 110, center.dy - 50);
      canvas.drawPath(circuitPath, paintLineCyan);

      // 5. Bottom-Right Percentage Circle from image
      final brCenter = Offset(size.width - 60, size.height - 160);
      canvas.drawCircle(brCenter, 40, paintLineCyan);
      
      final ringPaint = Paint()..color = cyan.withOpacity(0.05)..style = PaintingStyle.fill;
      canvas.drawCircle(brCenter, 35, ringPaint);
      
      TextPainter(
        text: TextSpan(
          text: "SYS_LOAD\n84%",
          style: TextStyle(color: cyan, fontSize: 7, fontFamily: "monospace", fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout()..paint(canvas, brCenter + const Offset(-15, -8));
    }
  }

  @override
  bool shouldRepaint(covariant HudPainter oldDelegate) => 
      oldDelegate.rotation != rotation || 
      oldDelegate.systemState != systemState ||
      oldDelegate.activeModel != activeModel;
}
