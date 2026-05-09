import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/chat_message_model.dart';
import '../../tasks/viewmodels/task_viewmodel.dart';
import '../../habits/viewmodels/habit_viewmodel.dart';
import '../../stats/viewmodels/analytics_viewmodel.dart';
import '../../../services/speech_service.dart';
import '../../../services/biometric_sensor_service.dart';
import '../services/ai_service.dart';

class AIChatState {
  final List<ChatMessageModel> messages;
  final bool isStreaming;
  final String activePersonality;
  final String? errorMessage;

  const AIChatState({
    this.messages = const [],
    this.isStreaming = false,
    this.activePersonality = 'Tony Stark',
    this.errorMessage,
  });

  AIChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isStreaming,
    String? activePersonality,
    String? errorMessage,
  }) {
    return AIChatState(
      messages: messages ?? this.messages,
      isStreaming: isStreaming ?? this.isStreaming,
      activePersonality: activePersonality ?? this.activePersonality,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AIChatViewModel extends StateNotifier<AIChatState> {
  final Ref _ref;
  final AIService _aiService = AIService();

  AIChatViewModel(this._ref) : super(const AIChatState(messages: [])) {
    // Add initial greeting from FRIDAY
    state = AIChatState(
      messages: [
        ChatMessageModel(
          role: 'assistant',
          content: "Hello! I am FRIDAY, your personal AI Discipline and Productivity Coach. Ready to conquer your habits today?",
          timestamp: DateTime.now(),
        ),
      ],
    );

    // Automatically speak the greeting on app startup!
    Future.delayed(const Duration(milliseconds: 1500), () {
      SpeechService().speak("Hello! I am FRIDAY, your personal AI Discipline and Productivity Coach. Ready to conquer your habits today?");
    });
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Stop speaking when user sends a new message
    SpeechService().stop();

    final userMessage = ChatMessageModel(
      role: 'user',
      content: text,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isStreaming: true,
      errorMessage: null,
    );

    final assistantPlaceholder = ChatMessageModel(
      role: 'assistant',
      content: '',
      timestamp: DateTime.now(),
    );

    state = state.copyWith(messages: [...state.messages, assistantPlaceholder]);

    // Retrieve active performance context from Riverpod
    final taskState = _ref.read(taskViewModelProvider);
    final habitState = _ref.read(habitViewModelProvider);
    final analyticsState = _ref.read(analyticsViewModelProvider);
    final vitals = BiometricSensorService().getVitals();

    final contextData = {
      'tasks': taskState.todayTasks.map((t) {
        final habitTitle = habitState.habits
                .where((h) => h.id == t.habitId)
                .firstOrNull
                ?.title ??
            'Task';
        return {
          'title': habitTitle,
          'status': t.completed ? 'completed' : 'pending',
        };
      }).toList(),
      'habits': habitState.habits
          .map((h) => {'title': h.title, 'streak': h.streak})
          .toList(),
      'discipline_score': (analyticsState.analytics?.disciplineScore ?? 100).toInt(),
      'biometrics': {
        'sleep_duration': vitals.sleepDuration.toStringAsFixed(1),
        'sleep_quality': vitals.sleepQuality,
        'heart_rate': vitals.heartRate,
        'focus_hours': vitals.activeFocusHours.toStringAsFixed(1),
      }
    };

    try {
      final messagesPayload = state.messages
          .take(state.messages.length - 1) // exclude placeholder
          .map((m) => {
                'role': m.role,
                'content': m.content.startsWith('[FRIDAY Core')
                    ? m.content.substring(m.content.indexOf('Ready to deploy.]') + 17).trim()
                    : m.content,
              })
          .toList();

      final streamResponse = await _aiService.streamChatDirect(
        model: 'phi',
        messages: messagesPayload,
        context: contextData,
      );

      final buffer = StringBuffer();

      // Decode the direct Ollama JSON stream chunks
      await for (final chunkBytes in streamResponse.stream) {
        final chunk = utf8.decode(chunkBytes);
        final lines = chunk.split('\n');
        
        for (final line in lines) {
          if (line.trim().isEmpty) continue;
          try {
            final parsed = jsonDecode(line);
            final content = parsed['message']?['content'] ?? parsed['response'] ?? '';
            buffer.write(content);

            final updatedMessages = List<ChatMessageModel>.from(state.messages);
            if (updatedMessages.isNotEmpty) {
              updatedMessages[updatedMessages.length - 1] = ChatMessageModel(
                role: 'assistant',
                content: buffer.toString(),
                timestamp: DateTime.now(),
              );
              state = state.copyWith(messages: updatedMessages);
            }
          } catch (_) {}
        }
      }

      // Stream finished! Vocalize the complete reply.
      SpeechService().speak(buffer.toString());

    } catch (e) {
      final updatedMessages = List<ChatMessageModel>.from(state.messages);
      if (updatedMessages.isNotEmpty) {
        updatedMessages[updatedMessages.length - 1] = ChatMessageModel(
          role: 'assistant',
          content: "FRIDAY Core Offline. Please ensure Ollama is active on port 11434 and 'phi' is loaded.",
          timestamp: DateTime.now(),
        );
        state = state.copyWith(
          messages: updatedMessages,
          errorMessage: e.toString(),
        );
      }
    } finally {
      state = state.copyWith(isStreaming: false);
    }
  }

  void changePersonality(String newPersonality) {
    SpeechService().stop();
    state = state.copyWith(
      activePersonality: newPersonality,
      messages: [
        ...state.messages,
        ChatMessageModel(
          role: 'assistant',
          content: "[FRIDAY Core Protocol Shifted to: $newPersonality Mode. Ready to deploy.]",
          timestamp: DateTime.now(),
        ),
      ],
    );
    SpeechService().speak("Protocol shifted to $newPersonality mode.");
  }

  void clearChat() {
    SpeechService().stop();
    state = AIChatState(
      activePersonality: state.activePersonality,
      messages: [
        ChatMessageModel(
          role: 'assistant',
          content: "Hello! I am FRIDAY, your personal AI Discipline and Productivity Coach. Ready to conquer your habits today?",
          timestamp: DateTime.now(),
        ),
      ],
    );
  }
}

final aiChatViewModelProvider =
    StateNotifierProvider<AIChatViewModel, AIChatState>((ref) {
      return AIChatViewModel(ref);
    });
