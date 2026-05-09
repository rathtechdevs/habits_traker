class MockWindow {
  final Map<String, String> localStorage = {};
  final dynamic speechSynthesis = null;
  final dynamic webkitSpeechRecognition = null;
}

class SpeechSynthesisUtterance {
  dynamic voice;
  double rate = 1.0;
  double pitch = 1.0;
  SpeechSynthesisUtterance(String text);
}

final window = MockWindow();
