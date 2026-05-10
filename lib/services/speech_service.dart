import 'dart:io';
import 'package:flutter/foundation.dart';
import '../services/mock_html.dart' if (dart.library.html) 'dart:html' as html;

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  bool get isSupported => true;

  // Configuration settings
  bool ttsEnabled = true;
  double speechRate = 1.05;
  double speechPitch = 1.1;

  // Internal handle to current active speech process!
  Process? _currentSpeechProcess;

  void speak(String text) {
    if (!ttsEnabled) return;
    
    // Force stop previous speech before starting new one
    stop();

    // Remove markdown formatting / quotes before feeding to engine
    final cleanText = text
        .replaceAll('*', '')
        .replaceAll('#', '')
        .replaceAll('`', '')
        .replaceAll('"', "'")
        .replaceAll('\n', ' ')
        .trim();

    if (cleanText.isEmpty) return;

    if (kIsWeb) {
      try {
        final synth = html.window.speechSynthesis;
        if (synth != null) {
          final utterance = html.SpeechSynthesisUtterance(cleanText);
          utterance.rate = speechRate; 
          utterance.pitch = speechPitch; 
          synth.speak(utterance);
        }
      } catch (e) {
        debugPrint('Error on Web Speech: $e');
      }
    } else if (Platform.isWindows) {
      try {
        // 🌌 THE ULTIMATE SYNC-ENGINE SCRIPT
        // Uses synchronous .Speak() to ensure buffer streaming remains active until output is done!
        final psCommand = 'Add-Type -AssemblyName System.Speech; \$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer; \$synth.Speak("$cleanText")';
        
        // Start the sub-process and store the reference!
        Process.start('powershell', ['-NoProfile', '-Command', psCommand]).then((proc) {
          _currentSpeechProcess = proc;
        });
      } catch (e) {
        debugPrint('Error initiating Windows speech: $e');
      }
    }
  }

  void stop() {
    if (kIsWeb) {
      try {
        html.window.speechSynthesis?.cancel();
      } catch (_) {}
    } else if (Platform.isWindows) {
      try {
        // Target killing ONLY the output audio process, NOT hurting the STT engine!
        if (_currentSpeechProcess != null) {
          _currentSpeechProcess!.kill();
          _currentSpeechProcess = null;
        }
      } catch (_) {}
    }
  }
}
