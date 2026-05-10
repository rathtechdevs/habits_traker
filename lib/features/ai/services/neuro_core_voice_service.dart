import 'dart:math';
import '../../../services/speech_service.dart';
import '../models/neuro_core_state.dart';

class NeuroCoreVoiceService {
  static final NeuroCoreVoiceService _instance = NeuroCoreVoiceService._internal();
  factory NeuroCoreVoiceService() => _instance;
  NeuroCoreVoiceService._internal();

  /// Automatically parses user transcript and returns matching spoken reply
  String processVoiceCommand(String query, NeuroCoreLanguage activeLang) {
    final cleanQuery = query.toLowerCase().trim();

    // 1. Detect language if autoDetect is enabled
    NeuroCoreLanguage detectedLang = activeLang;
    if (activeLang == NeuroCoreLanguage.autoDetect) {
      if (cleanQuery.contains('kudu') || cleanQuery.contains('pannu') || cleanQuery.contains('enaku') || cleanQuery.contains('venda')) {
        detectedLang = NeuroCoreLanguage.tanglish;
      } else if (RegExp(r'[\u0b80-\u0bff]').hasMatch(query)) {
        detectedLang = NeuroCoreLanguage.tamil;
      } else {
        detectedLang = NeuroCoreLanguage.english;
      }
    }

    // 2. Command Parsing logic (English, Tamil, Tanglish)
    if (cleanQuery.contains('motivation') || cleanQuery.contains('ஊக்கம்')) {
      if (detectedLang == NeuroCoreLanguage.tanglish) {
        return "⚡ Neenga already progress pannitu irukeenga. Inniku small consistency tomorrow massive transformation.";
      } else if (detectedLang == NeuroCoreLanguage.tamil) {
        return "⚡ நீங்கள் ஏற்கனவே முன்னேறி வருகிறீர்கள். இன்றைய தொடர்ச்சி நாளைய பெரும் வெற்றி!";
      } else {
        return "⚡ Your discipline creates your destiny. Keep pushing, consistency is your ultimate weapon.";
      }
    }

    if (cleanQuery.contains('task') || cleanQuery.contains('pending') || cleanQuery.contains('வேலை')) {
      if (detectedLang == NeuroCoreLanguage.tanglish) {
        return "⚡ Pending list la gym workout pending la iruku. Speed up pannunga!";
      } else if (detectedLang == NeuroCoreLanguage.tamil) {
        return "⚡ உங்களுக்கு மூன்று நிலுவையில் உள்ள பணிகள் உள்ளன. உடற்பயிற்சி செய்யத் தொடங்குங்கள்.";
      } else {
        return "⚡ You currently have 3 pending tasks today. Highest priority: Complete Gym workout.";
      }
    }

    if (cleanQuery.contains('focus') || cleanQuery.contains('கவனம்')) {
      if (detectedLang == NeuroCoreLanguage.tanglish) {
        return "⚡ Focus mode activate aayiduchu. Concentration levels high!";
      } else if (detectedLang == NeuroCoreLanguage.tamil) {
        return "⚡ கவனக் குவிப்பு முறை செயல்படுத்தப்பட்டது.";
      } else {
        return "⚡ Focus mode activated. Synchronizing focus waves now.";
      }
    }

    // Default general replies
    if (detectedLang == NeuroCoreLanguage.tanglish) {
      return "⚡ Winsy connecting. Solunga, ungaluku enna help venum?";
    } else if (detectedLang == NeuroCoreLanguage.tamil) {
      return "⚡ வின்ஸி ஆன்லைனில் உள்ளது. உங்களுக்கு என்ன உதவி வேண்டும்?";
    } else {
      return "⚡ Winsy online. Ready to optimize your productive frequencies.";
    }
  }

  /// Triggers premium vocal feedback using SpeechService
  void speak(String text) {
    SpeechService().speak(text);
  }
}
