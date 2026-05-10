enum NeuroCoreLanguage { english, tamil, tanglish, autoDetect }

/// Mirrors the Python AI Core's SystemState enum exactly.
enum NeuroAssistantState {
  offline,
  initializing,
  idle,
  lowPowerListening,
  wakeWordDetected,
  activatingAi,
  listening,
  thinking,
  streamingResponse,
  speaking,
  cooldown,
  error,
}

/// Helper to parse Python state strings into enum values.
NeuroAssistantState parseAssistantState(String value) {
  switch (value) {
    case 'offline':              return NeuroAssistantState.offline;
    case 'initializing':         return NeuroAssistantState.initializing;
    case 'idle':                 return NeuroAssistantState.idle;
    case 'low_power_listening':  return NeuroAssistantState.lowPowerListening;
    case 'wake_word_detected':   return NeuroAssistantState.wakeWordDetected;
    case 'activating_ai':        return NeuroAssistantState.activatingAi;
    case 'listening':            return NeuroAssistantState.listening;
    case 'thinking':             return NeuroAssistantState.thinking;
    case 'streaming_response':   return NeuroAssistantState.streamingResponse;
    case 'speaking':             return NeuroAssistantState.speaking;
    case 'cooldown':             return NeuroAssistantState.cooldown;
    case 'error':                return NeuroAssistantState.error;
    default:                     return NeuroAssistantState.idle;
  }
}

class NeuroCoreState {
  final NeuroCoreLanguage language;
  final NeuroAssistantState assistantState;
  final bool isContinuousListening;
  final String currentTranscript;
  final String lastAIResponse;
  final String activeModel;
  final String personality;
  final bool pythonCoreConnected;
  final double currentVolume; // 🎙️ Real-time normalized mic volume (0.0 to 1.0 or raw RMS)
  final List<String> coreLogs; 
  final bool isTerminalPinned; // 📌 Enables persistent floating terminal everywhere

  const NeuroCoreState({
    this.language = NeuroCoreLanguage.autoDetect,
    this.assistantState = NeuroAssistantState.offline,
    this.isContinuousListening = true,
    this.currentTranscript = '',
    this.lastAIResponse = '',
    this.activeModel = '',
    this.personality = 'Tony Stark',
    this.pythonCoreConnected = false,
    this.currentVolume = 0.0,
    this.coreLogs = const [],
    this.isTerminalPinned = false,
  });

  NeuroCoreState copyWith({
    NeuroCoreLanguage? language,
    NeuroAssistantState? assistantState,
    bool? isContinuousListening,
    String? currentTranscript,
    String? lastAIResponse,
    String? activeModel,
    String? personality,
    bool? pythonCoreConnected,
    double? currentVolume,
    List<String>? coreLogs,
    bool? isTerminalPinned,
  }) {
    return NeuroCoreState(
      language: language ?? this.language,
      assistantState: assistantState ?? this.assistantState,
      isContinuousListening: isContinuousListening ?? this.isContinuousListening,
      currentTranscript: currentTranscript ?? this.currentTranscript,
      lastAIResponse: lastAIResponse ?? this.lastAIResponse,
      activeModel: activeModel ?? this.activeModel,
      personality: personality ?? this.personality,
      pythonCoreConnected: pythonCoreConnected ?? this.pythonCoreConnected,
      currentVolume: currentVolume ?? this.currentVolume,
      coreLogs: coreLogs ?? this.coreLogs,
      isTerminalPinned: isTerminalPinned ?? this.isTerminalPinned,
    );
  }
}
