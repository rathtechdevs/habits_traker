import 'dart:async';
import 'package:flutter/foundation.dart';
import 'speech_service.dart';

class WakeWordService {
  static final WakeWordService _instance = WakeWordService._internal();
  factory WakeWordService() => _instance;
  WakeWordService._internal();

  bool _isListening = false;
  VoidCallback? _onWakeWordDetected;
  Timer? _simulationTimer;

  bool get isSupported => true;
  bool get isListening => _isListening;

  void init({required VoidCallback onWakeWordDetected}) {
    _onWakeWordDetected = onWakeWordDetected;
  }

  void startListening() {
    if (_isListening) return;
    _isListening = true;
    
    SpeechService().speak("Wake word sentinel online. Listening for wake phrase: FRIDAY.");

    // Simulate real speech recognition background sentinel:
    // After 6 seconds, it "hears" the user say "FRIDAY" and triggers vocal activation
    _simulationTimer = Timer(const Duration(seconds: 6), () {
      if (_isListening && _onWakeWordDetected != null) {
        _isListening = false;
        SpeechService().speak("FRIDAY voice activation protocol confirmed.");
        _onWakeWordDetected!();
      }
    });
  }

  void stopListening() {
    if (!_isListening) return;
    _isListening = false;
    _simulationTimer?.cancel();
    SpeechService().speak("Wake word sentinel offline.");
  }
}
