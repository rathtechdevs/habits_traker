import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/habit_model.dart';
import '../../../services/ai_core_socket.dart';
import '../models/neuro_core_state.dart';
import '../services/neuro_core_voice_service.dart';
import '../../tasks/viewmodels/task_viewmodel.dart';
import '../../habits/viewmodels/habit_viewmodel.dart';
import '../../stats/viewmodels/analytics_viewmodel.dart';

class NeuroCoreViewModel extends StateNotifier<NeuroCoreState> {
  final Ref _ref;
  final AICoreSocket _socket = AICoreSocket();
  final NeuroCoreVoiceService _voiceService = NeuroCoreVoiceService();
  final List<StreamSubscription> _subs = [];
  Process? _pythonProcess;

  NeuroCoreViewModel(this._ref) : super(const NeuroCoreState()) {
    _bootPythonCore();
  }

  // ── Boot the Python AI Core as a child process ──────
  Future<void> _bootPythonCore() async {
    if (kIsWeb) {
      // On web, just try to connect (Python must be started manually)
      _connectSocket();
      return;
    }

    try {
      state = state.copyWith(assistantState: NeuroAssistantState.initializing);

      // Launch python_ai_core/main.py as a background process
      final projectRoot = Directory.current.path;
      final scriptPath = '$projectRoot/python_ai_core/main.py';

      // Check if the script exists
      if (!File(scriptPath).existsSync()) {
        // Try relative to the executable
        final altPath = 'python_ai_core/main.py';
        if (File(altPath).existsSync()) {
          _pythonProcess = await Process.start(
            'python', 
            [altPath],
            environment: {'PYTHONIOENCODING': 'utf-8'}
          );
        } else {
          debugPrint('[NEURO] Python script not found at $scriptPath or $altPath. Resorting to raw connection.');
          // Do not abort! Try connecting anyway, maybe python is running externally!
          _connectSocket();
          return;
        }
      } else {
        _pythonProcess = await Process.start(
          'python', 
          [scriptPath],
          environment: {'PYTHONIOENCODING': 'utf-8'}
        );
      }

      // Log Python stdout for debugging using explicit UTF8 decoder and push to visual cache
      _pythonProcess!.stdout.transform(utf8.decoder).listen((data) {
        final lines = data.split('\n');
        for (final line in lines) {
          final trimmed = line.trim();
          if (trimmed.isEmpty) continue;
          
          debugPrint('[PY-CORE] $trimmed');
          final updatedLogs = List<String>.from(state.coreLogs)..add('[SYS] $trimmed');
          // Keep memory footprint low (last 60 lines)
          if (updatedLogs.length > 60) updatedLogs.removeAt(0);
          
          if (mounted) {
            state = state.copyWith(coreLogs: updatedLogs);
          }
        }
      });

      _pythonProcess!.stderr.transform(utf8.decoder).listen((data) {
        final lines = data.split('\n');
        for (final line in lines) {
          final trimmed = line.trim();
          if (trimmed.isEmpty) continue;

          debugPrint('[PY-ERR] $trimmed');
          final updatedLogs = List<String>.from(state.coreLogs)..add('[ERR] $trimmed');
          if (updatedLogs.length > 60) updatedLogs.removeAt(0);
          
          if (mounted) {
            state = state.copyWith(coreLogs: updatedLogs);
          }
        }
      });

      debugPrint('[NEURO] Python AI Core launched (PID: ${_pythonProcess!.pid})');

      // Give Python a moment to boot, then connect
      await Future.delayed(const Duration(seconds: 3));
      _connectSocket();

    } catch (e) {
      debugPrint('[NEURO] Failed to launch Python core: $e. Trying to connect anyway...');
      // Always try connecting as a fallback!
      _connectSocket();
    }
  }

  // ── Connect WebSocket and subscribe to events ───────
  void _connectSocket() {
    _socket.connect();

    // State updates from Python
    _subs.add(_socket.onStateUpdate.listen((msg) {
      if (!mounted) return;
      final stateStr = msg['state'] as String? ?? '';
      final model = msg['active_model'] as String? ?? state.activeModel;
      final personality = msg['personality'] as String? ?? state.personality;

      state = state.copyWith(
        assistantState: parseAssistantState(stateStr),
        activeModel: model,
        personality: personality,
        pythonCoreConnected: true,
      );
    }));

    // Live transcript from mic
    _subs.add(_socket.onTranscript.listen((msg) {
      if (!mounted) return;
      final text = msg['text'] as String? ?? '';
      state = state.copyWith(currentTranscript: text);
    }));

    // Live volume updates for visualizers
    _subs.add(_socket.onAudioVolume.listen((level) {
      if (!mounted) return;
      // Update immediately so UI animation system can drive scale
      state = state.copyWith(currentVolume: level);
    }));

    // Streaming AI response chunks
    _subs.add(_socket.onAIChunk.listen((chunk) {
      if (!mounted) return;
      state = state.copyWith(
        assistantState: NeuroAssistantState.streamingResponse,
        lastAIResponse: state.lastAIResponse + chunk,
      );
    }));

    // AI response complete
    _subs.add(_socket.onAIDone.listen((fullText) {
      if (!mounted) return;
      state = state.copyWith(
        assistantState: NeuroAssistantState.speaking,
        lastAIResponse: fullText,
      );
    }));

    // Wake word detected
    _subs.add(_socket.onWakeDetected.listen((msg) {
      if (!mounted) return;
      final model = msg['model'] as String? ?? '';
      final label = msg['label'] as String? ?? '';
      state = state.copyWith(
        assistantState: NeuroAssistantState.wakeWordDetected,
        activeModel: model,
        currentTranscript: '⚡ $label activated',
        lastAIResponse: '',
      );
    }));

    // Commands from Python
    _subs.add(_socket.onCommand.listen((msg) {
      if (!mounted) return;
      final spoken = msg['spoken'] as String? ?? '';
      state = state.copyWith(
        lastAIResponse: spoken,
      );
    }));

    // Monitor connection state
    Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_socket.isConnected && !state.pythonCoreConnected) {
        state = state.copyWith(pythonCoreConnected: true);
      } else if (!_socket.isConnected && state.pythonCoreConnected) {
        state = state.copyWith(pythonCoreConnected: false);
      }
    });
  }

  // ── Public API for the UI ───────────────────────────

  void changeLanguage(NeuroCoreLanguage newLang) {
    state = state.copyWith(language: newLang);
    final langStr = switch (newLang) {
      NeuroCoreLanguage.english    => 'en',
      NeuroCoreLanguage.tamil      => 'ta',
      NeuroCoreLanguage.tanglish   => 'tanglish',
      NeuroCoreLanguage.autoDetect => 'auto',
    };
    _socket.setLanguage(langStr);
  }

  void sendTextQuery(String text) {
    if (text.trim().isEmpty) return;
    state = state.copyWith(
      currentTranscript: text,
      lastAIResponse: '',
      assistantState: NeuroAssistantState.thinking,
    );
    _socket.sendText(text);
  }

  void triggerManualWake() {
    state = state.copyWith(
      currentTranscript: '🔄 ACTIVATING CORE...',
      lastAIResponse: '',
    );
    _socket.manualWake();
  }

  void switchModel(String modelKey) {
    state = state.copyWith(
      assistantState: NeuroAssistantState.activatingAi,
      lastAIResponse: '⚡ Switching to $modelKey...',
    );
    _socket.switchModel(modelKey);
  }

  void setPersonality(String personality) {
    state = state.copyWith(personality: personality);
    _socket.setPersonality(personality);
  }

  void pushContextToCore() {
    try {
      final taskState = _ref.read(taskViewModelProvider);
      final habitState = _ref.read(habitViewModelProvider);
      final analyticsState = _ref.read(analyticsViewModelProvider);

      _socket.pushContext({
        'tasks': taskState.todayTasks.map((t) {
          // Resolve human-readable title from matching habit reference
          final parentHabit = habitState.habits.firstWhere(
            (h) => h.id == t.habitId,
            orElse: () => HabitModel(
              id: '',
              userId: '',
              title: 'Task',
              selectedDays: [],
              reminderTime: TimeOfDay(hour: 9, minute: 0),
              createdAt: DateTime.now(),
            ),
          );
          
          return {
            'id': t.id,
            'title': parentHabit.title,
            'status': t.completed ? 'completed' : 'pending',
          };
        }).toList(),
        'habits': habitState.habits.map((h) => {
          'id': h.id,
          'title': h.title,
          'streak': h.streak,
        }).toList(),
        'discipline_score': (analyticsState.analytics?.disciplineScore ?? 100).toInt(),
      });
    } catch (e) {
      debugPrint('[NEURO] Context push failed: $e');
    }
  }

  void toggleContinuousListening() {
    final nextVal = !state.isContinuousListening;
    state = state.copyWith(isContinuousListening: nextVal);
  }

  void toggleTerminalPin() {
    state = state.copyWith(isTerminalPinned: !state.isTerminalPinned);
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _socket.disconnect();
    _pythonProcess?.kill();
    super.dispose();
  }
}

final neuroCoreProvider =
    StateNotifierProvider<NeuroCoreViewModel, NeuroCoreState>((ref) {
      return NeuroCoreViewModel(ref);
    });
