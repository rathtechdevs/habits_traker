import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';

// AI suggestions provider for dynamic content
class AIInsight {
  final String id;
  final String message;
  final String category;
  final DateTime createdAt;
  final bool isRead;

  AIInsight({
    required this.id,
    required this.message,
    required this.category,
    required this.createdAt,
    this.isRead = false,
  });

  AIInsight copyWith({
    String? id,
    String? message,
    String? category,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return AIInsight(
      id: id ?? this.id,
      message: message ?? this.message,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}

class AIState {
  final List<AIInsight> insights;
  final String currentSuggestion;
  final bool isLoading;
  final String? error;

  AIState({
    required this.insights,
    this.currentSuggestion = '',
    this.isLoading = false,
    this.error,
  });

  AIState copyWith({
    List<AIInsight>? insights,
    String? currentSuggestion,
    bool? isLoading,
    String? error,
  }) {
    return AIState(
      insights: insights ?? this.insights,
      currentSuggestion: currentSuggestion ?? this.currentSuggestion,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class AINotifier extends StateNotifier<AIState> {
  AINotifier() : super(AIState(insights: _mockInsights, currentSuggestion: _getRandomSuggestion()));

  static final List<AIInsight> _mockInsights = [
    AIInsight(
      id: '1',
      message: 'Great progress! Your 7-day streak shows amazing consistency.',
      category: 'motivation',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AIInsight(
      id: '2',
      message: 'Consider adding a 5-minute meditation habit to enhance your mental wellness.',
      category: 'suggestion',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    AIInsight(
      id: '3',
      message: 'Your completion rate has improved by 15% this week!',
      category: 'achievement',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
  ];

  static final List<String> _motivationalQuotes = [
    "The secret of getting ahead is getting started.",
    "Success is the sum of small efforts repeated day in and day out.",
    "Don't watch the clock; do what it does. Keep going.",
    "The only way to do great work is to love what you do.",
    "Believe you can and you're halfway there.",
    "Your limitation—it's only your imagination.",
    "Great things never come from comfort zones.",
    "Dream it. Wish it. Do it.",
    "Success doesn't just find you. You have to go out and get it.",
    "The harder you work for something, the greater you'll feel when you achieve it.",
  ];

  static final List<String> _habitSuggestions = [
    "Try adding a 5-minute meditation habit to reduce stress",
    "Consider a morning stretching routine for better flexibility",
    "How about a daily gratitude practice for mental wellness?",
    "Add a 10-minute reading habit to expand your knowledge",
    "Try a daily walk for physical and mental health",
    "Consider journaling for emotional clarity",
    "Add a hydration reminder to stay healthy",
    "Try a no-social-media habit for better focus",
    "Consider a daily learning habit for personal growth",
    "Add a bedtime routine for better sleep quality",
  ];

  static final List<String> _performanceInsights = [
    "Your consistency is impressive! Keep up the great work!",
    "You're building momentum with your daily habits!",
    "Your discipline is paying off - stay strong!",
    "Amazing dedication! You're becoming a habit master!",
    "Your commitment is remarkable! Keep it up!",
    "Outstanding consistency! You're crushing it!",
    "Your perseverance is admirable! Don't stop now!",
    "Incredible progress! You're on fire today!",
    "Your focus is unmatched! Keep pushing forward!",
    "You're setting a great example for yourself!",
  ];

  static final List<String> _streakEncouragement = [
    "Amazing consistency! You're building real momentum!",
    "Your dedication is inspiring! Keep pushing forward!",
    "Incredible streak! You're becoming a habit master!",
    "Your discipline is paying off! Stay strong!",
    "Legendary consistency! You're unstoppable!",
    "Your commitment is remarkable! Keep it up!",
    "Outstanding dedication! You're crushing it!",
    "Your perseverance is admirable! Don't stop now!",
    "Fantastic streak! You're on fire!",
    "Unbelievable consistency! You're a habit champion!",
  ];

  static String _getRandomSuggestion() {
    final random = Random();
    final suggestions = [
      ..._motivationalQuotes,
      ..._habitSuggestions,
      ..._performanceInsights,
      ..._streakEncouragement,
    ];
    return suggestions[random.nextInt(suggestions.length)];
  }

  void generateNewSuggestion() {
    state = state.copyWith(isLoading: true);
    
    // Simulate AI processing delay
    Future.delayed(const Duration(seconds: 1), () {
      final newSuggestion = _getRandomSuggestion();
      final newInsight = AIInsight(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: newSuggestion,
        category: _getCategory(newSuggestion),
        createdAt: DateTime.now(),
      );
      
      state = state.copyWith(
        currentSuggestion: newSuggestion,
        insights: [newInsight, ...state.insights],
        isLoading: false,
      );
    });
  }

  String _getCategory(String suggestion) {
    if (suggestion.toLowerCase().contains('add') || suggestion.toLowerCase().contains('try')) {
      return 'suggestion';
    } else if (suggestion.toLowerCase().contains('streak') || suggestion.toLowerCase().contains('consistency')) {
      return 'achievement';
    } else {
      return 'motivation';
    }
  }

  void markAsRead(String insightId) {
    state = state.copyWith(
      insights: state.insights.map((insight) {
        if (insight.id == insightId) {
          return insight.copyWith(isRead: true);
        }
        return insight;
      }).toList(),
    );
  }

  void markAllAsRead() {
    state = state.copyWith(
      insights: state.insights.map((insight) => insight.copyWith(isRead: true)).toList(),
    );
  }

  void deleteInsight(String insightId) {
    state = state.copyWith(
      insights: state.insights.where((insight) => insight.id != insightId).toList(),
    );
  }

  void refreshInsights() {
    generateNewSuggestion();
  }

  List<AIInsight> getUnreadInsights() {
    return state.insights.where((insight) => !insight.isRead).toList();
  }

  List<AIInsight> getInsightsByCategory(String category) {
    return state.insights.where((insight) => insight.category == category).toList();
  }

  void resetInsights() {
    state = state.copyWith(
      insights: _mockInsights,
      currentSuggestion: _getRandomSuggestion(),
    );
  }
}

final aiProvider = StateNotifierProvider<AINotifier, AIState>((ref) {
  return AINotifier();
});
