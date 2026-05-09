import 'package:flutter/foundation.dart';
import '../services/mock_html.dart' if (dart.library.html) 'dart:html' as html;

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  bool get isSupported => kIsWeb;

  // Dynamic user-configurable settings
  bool ttsEnabled = true;
  double speechRate = 1.05;
  double speechPitch = 1.1;

  void speak(String text) {
    if (!kIsWeb || !ttsEnabled) return;
    try {
      final synth = html.window.speechSynthesis;
      if (synth != null) {
        // Cancel any ongoing speech
        synth.cancel();
        
        // Remove markdown formatting / asterisks before speaking
        final cleanText = text.replaceAll('*', '').replaceAll('#', '').replaceAll('`', '');
        final utterance = html.SpeechSynthesisUtterance(cleanText);
        
        // Find a premium assistant or natural voice
        final voices = synth.getVoices();
        dynamic selectedVoice;
        for (final voice in voices) {
          final nameLower = (voice.name ?? '').toLowerCase();
          if (nameLower.contains('google') || nameLower.contains('natural') || nameLower.contains('female')) {
            selectedVoice = voice;
            break;
          }
        }
        
        if (selectedVoice != null) {
          utterance.voice = selectedVoice;
        }
        
        // Advanced sci-fi tuning
        utterance.rate = speechRate; 
        utterance.pitch = speechPitch; 
        
        synth.speak(utterance);
      }
    } catch (e) {
      debugPrint('Error speaking text: $e');
    }
  }

  void stop() {
    if (!kIsWeb) return;
    try {
      html.window.speechSynthesis?.cancel();
    } catch (_) {}
  }
}
