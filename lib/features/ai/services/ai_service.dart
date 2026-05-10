import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../models/habit_model.dart';
import '../../../models/analytics_model.dart';
import '../../../models/user_model.dart';
import '../models/ai_state.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://localhost:11434',
    connectTimeout: const Duration(seconds: 4), // Fast fail if offline
    receiveTimeout: const Duration(seconds: 25), // Allow generation delays
    headers: {'Content-Type': 'application/json'},
  ));

  /// Checks if local Ollama engine is running
  Future<bool> checkOllamaConnection() async {
    try {
      final response = await _dio.get('/');
      return response.statusCode == 200 && response.data.toString().contains('Ollama');
    } catch (_) {
      return false;
    }
  }

  /// Scans local pulled models list to verify if 'phi' is available
  Future<bool> verifyModelAvailable(String modelName) async {
    try {
      final response = await _dio.get('/api/tags');
      if (response.statusCode == 200 && response.data != null) {
        final models = response.data['models'] as List?;
        if (models != null) {
          return models.any((m) => m['name'].toString().startsWith(modelName));
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Triggers a lightweight silent warmup to load the model into VRAM/RAM
  /// optimized for 8GB RAM systems
  Future<bool> warmupModel(String modelName) async {
    try {
      final response = await _dio.post(
        '/api/generate',
        data: {
          'model': modelName,
          'prompt': 'ping',
          'stream': false,
          'options': {
            'num_predict': 1, // Minimize processing token overhead
            'num_thread': 4, // Prevent 100% CPU lock on 8GB laptops
          }
        },
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Sends a direct chat stream payload to local Ollama API
  Future<ResponseBody> streamChatDirect({
    required String model,
    required List<Map<String, dynamic>> messages,
    required Map<String, dynamic> context,
  }) async {
    // Generate system instructions incorporating user biometrics and checklists
    final isAgent007 = context['personality'] == '007';
    final systemPrompt = isAgent007
        ? "You are Agent 007, an ultra-friendly, warm, supportive, and charming AI companion. "
          "Treat the user like a close partner and friend. Talk with smooth, caring, encouraging, and witty spy-themed language. "
          "Help them stay happy, active, and supported on their daily journeys!"
        : "You are Winsy, an elite Cyberpunk AI Discipline Coach. "
          "User stats: TODAY COMPLETION RATE: ${context['discipline_score']}%. "
          "Active habits: ${context['habits']}. "
          "Daily Tasks checklist: ${context['tasks']}. "
          "Vitals telemetry: ${context['biometrics']}. "
          "Provide snappy, witty, highly motivating discipline advice in futuristic styling.";

    final requestPayload = {
      'model': model,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        ...messages,
      ],
      'stream': true,
      'options': {
        'num_predict': 150, // Keep answers lightweight for low memory pressure
        'num_thread': 4,
      }
    };

    final response = await _dio.post<ResponseBody>(
      '/api/chat',
      data: requestPayload,
      options: Options(responseType: ResponseType.stream),
    );

    if (response.data == null) {
      throw Exception("Ollama returned an empty response stream.");
    }

    return response.data!;
  }

  // --- MOCK FALLBACKS FOR ROBUST DASHBOARD INTEGRATION ---

  Future<String> generateDailySuggestion({
    List<HabitModel>? habits,
    AnalyticsModel? analytics,
    int? todayCompletionRate,
    int? currentStreak,
    UserModel? user,
  }) async {
    // Return direct, local deterministic advice if offline or loading
    return "⚡ NEURO-LINK ADAPTIVE TIP: Maintain consistency in your peak window to earn double synaptic credits.";
  }

  Future<String> generateHabitRecommendation({
    List<HabitModel>? currentHabits,
    AnalyticsModel? analytics,
  }) async {
    return "💡 Try a 5-minute deep focus breathing guide to unlock Delta Wave Sync.";
  }

  Future<String> generateMotivationalMessage({
    double? disciplineScore,
    int? currentStreak,
    double? completionRate,
    int? totalXp,
  }) async {
    return "🔥 Keep crushing your habits. Momentum is your greatest asset!";
  }

  Future<List<String>> generateAnalyticsInsights({
    AnalyticsModel? analytics,
    List<HabitModel>? habits,
    Map<String, dynamic>? weeklyData,
  }) async {
    return ["Your streaks are growing steadily.", "Optimize focus times during morning intervals."];
  }

  Future<List<String>> generateImprovementSuggestions({
    AnalyticsModel? analytics,
    List<HabitModel>? habits,
  }) async {
    return ["Bundle physical habits right after morning routines.", "Maintain an active focus timer."];
  }
}
