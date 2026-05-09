import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../../models/chat_message_model.dart';
import '../../tasks/viewmodels/task_viewmodel.dart';
import '../../habits/viewmodels/habit_viewmodel.dart';
import '../../stats/viewmodels/analytics_viewmodel.dart';

class AIChatState {
  final List<ChatMessageModel> messages;
  final bool isStreaming;
  final String? errorMessage;

  const AIChatState({
    this.messages = const [],
    this.isStreaming = false,
    this.errorMessage,
  });

  AIChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isStreaming,
    String? errorMessage,
  }) {
    return AIChatState(
      messages: messages ?? this.messages,
      isStreaming: isStreaming ?? this.isStreaming,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AIChatViewModel extends StateNotifier<AIChatState> {
  final Ref _ref;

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
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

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

    state = state.copyWith(
      messages: [...state.messages, assistantPlaceholder],
    );

    // Retrieve active performance context from Riverpod
    final taskState = _ref.read(taskViewModelProvider);
    final habitState = _ref.read(habitViewModelProvider);
    final analyticsState = _ref.read(analyticsViewModelProvider);

    final contextData = {
      'tasks': taskState.todayTasks.map((t) => {
        'title': t.title,
        'status': t.isCompleted ? 'completed' : 'pending',
      }).toList(),
      'habits': habitState.habits.map((h) => {
        'title': h.title,
        'streak': h.streak,
      }).toList(),
      'discipline_score': (analyticsState.analytics?.disciplineScore ?? 100).toInt(),
    };

    try {
      final client = http.Client();
      final request = http.Request(
        'POST',
        Uri.parse('http://localhost:8000/api/chat'),
      );
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        'messages': state.messages
            .take(state.messages.length - 1) // exclude placeholder
            .map((m) => m.toJson())
            .toList(),
        'context': contextData,
      });

      final streamedResponse = await client.send(request);
      
      if (streamedResponse.statusCode != 200) {
        throw Exception('Server returned status code ${streamedResponse.statusCode}');
      }

      final buffer = StringBuffer();
      
      await for (final chunk in streamedResponse.stream.transform(utf8.decoder)) {
        buffer.write(chunk);
        
        final updatedMessages = List<ChatMessageModel>.from(state.messages);
        if (updatedMessages.isNotEmpty) {
          updatedMessages[updatedMessages.length - 1] = ChatMessageModel(
            role: 'assistant',
            content: buffer.toString(),
            timestamp: DateTime.now(),
          );
          state = state.copyWith(messages: updatedMessages);
        }
      }
    } catch (e) {
      final updatedMessages = List<ChatMessageModel>.from(state.messages);
      if (updatedMessages.isNotEmpty) {
        updatedMessages[updatedMessages.length - 1] = ChatMessageModel(
          role: 'assistant',
          content: "I'm having trouble connecting to my local server right now. Please ensure the local FastAPI and Ollama servers are active.",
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

  void clearChat() {
    state = AIChatState(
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

final aiChatViewModelProvider = StateNotifierProvider<AIChatViewModel, AIChatState>((ref) {
  return AIChatViewModel(ref);
});
