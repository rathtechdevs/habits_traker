import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

/// 🌌 A pure-genius, ultra-stable native Windows Speech-to-Text Streaming engine.
/// Bypasses the broken beta Dart package and hooks directly into 
/// native Microsoft System.Speech Event Streams via stdout pipeline!
class WindowsSttBridge {
  static Process? _currentProcess;

  static Future<void> startListening({
    required Function(String partial) onPartial,
    required Function(String text) onFinal,
    required Function() onError,
  }) async {
    try {
      await stop(); // Clean any previous sessions

      // 🎙️ The genius system bridge script: hooks deep into the .NET runtime event loop
      final script = '''
Add-Type -AssemblyName System.Speech
\$recognizer = New-Object System.Speech.Recognition.SpeechRecognitionEngine
\$recognizer.SetInputToDefaultAudioDevice()
\$recognizer.LoadGrammar((New-Object System.Speech.Recognition.DictationGrammar))

\$null = Register-ObjectEvent -InputObject \$recognizer -EventName SpeechHypothesized -Action {
    \$txt = \$EventArgs.Result.Text.Replace("\n"," ").Replace("\r"," ")
    [Console]::Out.WriteLine("PARTIAL:" + \$txt)
}

\$null = Register-ObjectEvent -InputObject \$recognizer -EventName SpeechRecognized -Action {
    \$txt = \$EventArgs.Result.Text.Replace("\n"," ").Replace("\r"," ")
    [Console]::Out.WriteLine("FINAL:" + \$txt)
}

\$recognizer.RecognizeAsync([System.Speech.Recognition.RecognizeMode]::Multiple)

# Keep context loop alive
while (\$true) { Start-Sleep -Milliseconds 50 }
''';

      // Start the sub-thread process asynchronously
      _currentProcess = await Process.start('powershell', ['-NoProfile', '-Command', script]);

      // 🌊 Stream stdout decoding for live, real-time character-by-character feeding!
      _currentProcess!.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) return;
        
        debugPrint("🎙️ WIN-STT RAW: $trimmed");

        if (trimmed.startsWith("PARTIAL:")) {
          final content = trimmed.replaceFirst("PARTIAL:", "").trim();
          onPartial(content);
        } else if (trimmed.startsWith("FINAL:")) {
          final content = trimmed.replaceFirst("FINAL:", "").trim();
          onFinal(content);
          stop(); // Terminate engine cycle upon final capture
        }
      }, onError: (e) {
        debugPrint("STT Stream Error: $e");
        onError();
      });

    } catch (e) {
      debugPrint("CRITICAL STT BRIDGE FAIL: $e");
      onError();
    }
  }

  /// Gracefully closes native handles
  static Future<void> stop() async {
    try {
      if (_currentProcess != null) {
        _currentProcess?.kill();
        _currentProcess = null;
      }
    } catch (_) {}
  }
}
