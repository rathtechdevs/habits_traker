import 'dart:async';
import 'package:flutter/foundation.dart';
import 'windows_stt_bridge.dart'; // THE MASTER ENGINE
import 'speech_service.dart';

/// 🌌 Seamlessly listens silently in the background using Native Win32 core.
class WakeWordService {
  static final WakeWordService _instance = WakeWordService._internal();
  factory WakeWordService() => _instance;
  WakeWordService._internal();

  bool _isListening = false;
  VoidCallback? _onWakeWordDetected;

  bool get isSupported => true;
  bool get isListening => _isListening;

  /// Prepares the hooks
  Future<void> init({required VoidCallback onWakeWordDetected}) async {
    _onWakeWordDetected = onWakeWordDetected;
  }

  /// 🎤 Silently engages the native desktop listening loop
  Future<void> startListening() async {
    if (_isListening) return;
    _isListening = true;
    debugPrint("👂 Native Silent Wake-Listening Enacted...");

    await WindowsSttBridge.startListening(
      onPartial: (partial) {
        final phrase = partial.toLowerCase();
        if (phrase.contains("winsy") || phrase.contains("daddy")) {
          _triggerWakeWord();
        }
      },
      onFinal: (finalPhrase) {
        final phrase = finalPhrase.toLowerCase();
        if (phrase.contains("winsy") || phrase.contains("daddy")) {
          _triggerWakeWord();
        }
      },
      onError: () {
        _isListening = false;
      },
    );
  }

  void _triggerWakeWord() {
    stopListening();
    SpeechService().speak("Welcome back, Boss. All systems fully operational.");
    if (_onWakeWordDetected != null) {
      _onWakeWordDetected!();
    }
  }

  void stopListening() {
    _isListening = false;
    WindowsSttBridge.stop();
  }
}
