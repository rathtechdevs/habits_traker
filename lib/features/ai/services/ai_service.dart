import 'dart:math';
import '../../../models/habit_model.dart';
import '../../../models/analytics_model.dart';
import '../../../models/user_model.dart';
import '../../../core/constants/app_constants.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  // Mock AI responses since we don't have a real API
  final List<String> _motivationalQuotes = [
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

  final List<String> _habitSuggestions = [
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

  final List<String> _streakEncouragement = [
    "Amazing consistency! You're building real momentum!",
    "Your dedication is inspiring! Keep pushing forward!",
    "Incredible streak! You're becoming a habit master!",
    "Your discipline is paying off! Stay strong!",
    "Legendary consistency! You're unstoppable!",
    "Your commitment is remarkable! Keep it up!",
    "Outstanding dedication! You're crushing it!",
    "Your perseverance is admirable! Don't stop now!",
  ];

  /// Generate daily AI suggestion based on user data
  Future<String> generateDailySuggestion({
    List<HabitModel>? habits,
    AnalyticsModel? analytics,
    int? todayCompletionRate,
    int? currentStreak,
    UserModel? user,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    final random = Random();
    
    // Suggest cyber augments or tech tree nodes if user has high credits
    if (user != null && user.credits >= 150 && random.nextBool()) {
      if (user.unlockedNodes.isEmpty) {
        return "🧠 You have ${user.credits} N-Credits! Unlock your first Node like 'Focus Buffer v1.0' (C1) in the Synaptic Tech Tree to boost your habits.";
      }
      if (user.credits >= 350 && !user.activeAugments.contains('kiroshi')) {
        return "👁️ Cyberware detected: You can now install the 'Kiroshi Focus Array' in the Neuro-Augment Shop to boost all study habit XP by +10%!";
      }
      if (user.activeAugments.contains('adrenaline') && todayCompletionRate != null && todayCompletionRate < 100) {
        return "💉 Tactical Advice: You have 'Adrenaline Booster' active! Complete all pending tasks today to harvest double N-Credits!";
      }
    }
    
    // Base suggestion on user's current state
    if (currentStreak != null && currentStreak >= 7) {
      return _getStreakBasedSuggestion(currentStreak, random);
    }
    
    if (todayCompletionRate != null && todayCompletionRate < 50) {
      return _getLowCompletionSuggestion(random);
    }
    
    if (habits != null && habits.length < 3) {
      return _getNewHabitSuggestion(random);
    }
    
    if (analytics != null && analytics.disciplineScore < 40) {
      return _getMotivationalSuggestion(random);
    }
    
    // Default suggestion
    return _getGeneralSuggestion(random);
  }

  /// Generate personalized habit recommendation
  Future<String> generateHabitRecommendation({
    List<HabitModel>? currentHabits,
    AnalyticsModel? analytics,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final random = Random();
    final suggestions = <String>[];
    
    // Analyze current habits and suggest complementary ones
    if (currentHabits != null) {
      final hasPhysicalActivity = currentHabits.any((h) => 
          h.title.toLowerCase().contains('exercise') ||
          h.title.toLowerCase().contains('workout') ||
          h.title.toLowerCase().contains('run'));
      
      final hasMentalWellness = currentHabits.any((h) => 
          h.title.toLowerCase().contains('meditate') ||
          h.title.toLowerCase().contains('journal') ||
          h.title.toLowerCase().contains('read'));
      
      if (!hasPhysicalActivity) {
        suggestions.add("Add a 10-minute daily walk for physical health");
      }
      
      if (!hasMentalWellness) {
        suggestions.add("Try 5 minutes of meditation for mental clarity");
      }
      
      if (currentHabits.length < 5) {
        suggestions.add("Consider a gratitude practice for positivity");
      }
    }
    
    // If no specific suggestions, return a general one
    if (suggestions.isEmpty) {
      suggestions.add(_habitSuggestions[random.nextInt(_habitSuggestions.length)]);
    }
    
    return suggestions[random.nextInt(suggestions.length)];
  }

  /// Generate motivational message based on performance
  Future<String> generateMotivationalMessage({
    double? disciplineScore,
    int? currentStreak,
    double? completionRate,
    int? totalXp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final random = Random();
    
    // High performer
    if (disciplineScore != null && disciplineScore >= 80) {
      return "Outstanding performance! You're in the top tier of habit masters! 🚀";
    }
    
    // Good streak
    if (currentStreak != null && currentStreak >= 7) {
      return _streakEncouragement[random.nextInt(_streakEncouragement.length)];
    }
    
    // Good completion rate
    if (completionRate != null && completionRate >= 0.8) {
      return "Excellent consistency! Your dedication is paying off! 💪";
    }
    
    // High XP earner
    if (totalXp != null && totalXp >= 1000) {
      return "Incredible progress! You've accumulated significant XP! ⭐";
    }
    
    // Default motivational quote
    return _motivationalQuotes[random.nextInt(_motivationalQuotes.length)];
  }

  /// Generate analytics insights
  Future<List<String>> generateAnalyticsInsights({
    AnalyticsModel? analytics,
    List<HabitModel>? habits,
    Map<String, dynamic>? weeklyData,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final insights = <String>[];
    final random = Random();
    
    if (analytics == null) return insights;
    
    // Streak insights
    if (analytics.currentStreak >= 7) {
      insights.add("Your ${analytics.currentStreak}-day streak shows amazing commitment!");
    } else if (analytics.currentStreak >= 3) {
      insights.add("You're building momentum with a ${analytics.currentStreak}-day streak!");
    } else if (analytics.currentStreak == 0) {
      insights.add("Every journey starts with a single step. Start building your streak today!");
    }
    
    // Completion rate insights
    if (analytics.completionRate >= 0.8) {
      insights.add("80%+ completion rate! You're crushing your goals!");
    } else if (analytics.completionRate >= 0.6) {
      insights.add("Good consistency! Room to grow even more!");
    } else if (analytics.completionRate < 0.4) {
      insights.add("Focus on completing your most important habits first");
    }
    
    // Habit count insights
    if (analytics.activeHabits >= 5) {
      insights.add("Managing ${analytics.activeHabits} habits shows great discipline!");
    } else if (analytics.activeHabits < 3) {
      insights.add("Consider adding 1-2 more habits to accelerate your growth");
    }
    
    // XP insights
    if (analytics.totalXpEarned >= 500) {
      insights.add("You've earned ${analytics.totalXpEarned} XP! Your efforts are adding up!");
    }
    
    // Best day insights
    if (analytics.weeklyCompletion.isNotEmpty) {
      final bestDay = analytics.getBestDayOfWeek();
      if (bestDay != 'No data') {
        insights.add("$bestDay is your strongest performance day - leverage it!");
      }
    }
    
    return insights;
  }

  /// Generate improvement suggestions
  Future<List<String>> generateImprovementSuggestions({
    AnalyticsModel? analytics,
    List<HabitModel>? habits,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final suggestions = <String>[];
    final random = Random();
    
    if (analytics == null) return suggestions;
    
    // Low completion rate suggestions
    if (analytics.completionRate < 0.5) {
      suggestions.add("Focus on 2-3 core habits instead of spreading yourself too thin");
      suggestions.add("Try habit stacking - link new habits to existing ones");
      suggestions.add("Set up reminders for your most important habits");
    }
    
    // Low streak suggestions
    if (analytics.currentStreak < 3) {
      suggestions.add("Start with easier habits to build momentum");
      suggestions.add("Don't break the chain - focus on consistency over perfection");
      suggestions.add("Use the '2-day rule' - never miss twice in a row");
    }
    
    // Low discipline score suggestions
    if (analytics.disciplineScore < 50) {
      suggestions.add("Review your habit schedule - are they realistic?");
      suggestions.add("Consider reducing difficulty of some habits");
      suggestions.add("Focus on morning habits for better success rates");
    }
    
    return suggestions;
  }

  /// Generate personalized challenge
  Future<Map<String, dynamic>> generateWeeklyChallenge({
    AnalyticsModel? analytics,
    List<HabitModel>? habits,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final random = Random();
    final challenges = [
      {
        'title': 'Perfect Week Challenge',
        'description': 'Complete 100% of your habits for 7 days straight',
        'difficulty': 'Hard',
        'xpReward': 100,
        'icon': '🔥',
      },
      {
        'title': 'Early Bird Challenge',
        'description': 'Complete all morning habits before 8 AM for 5 days',
        'difficulty': 'Medium',
        'xpReward': 50,
        'icon': '🌅',
      },
      {
        'title': 'Habit Explorer',
        'description': 'Try one new habit for 7 consecutive days',
        'difficulty': 'Easy',
        'xpReward': 30,
        'icon': '🚀',
      },
      {
        'title': 'Streak Master',
        'description': 'Maintain or improve your current streak all week',
        'difficulty': 'Medium',
        'xpReward': 60,
        'icon': '⚡',
      },
      {
        'title': 'Consistency King',
        'description': 'Complete at least 80% of habits daily for 7 days',
        'difficulty': 'Medium',
        'xpReward': 70,
        'icon': '👑',
      },
    ];
    
    return challenges[random.nextInt(challenges.length)];
  }

  // Private helper methods
  
  String _getStreakBasedSuggestion(int streak, Random random) {
    if (streak >= 30) {
      return "Incredible ${streak}-day streak! You're a habit legend! Consider mentoring others.";
    } else if (streak >= 14) {
      return "Amazing ${streak}-day streak! Time to level up your habits or add a new challenge.";
    } else if (streak >= 7) {
      return "Great ${streak}-day streak! Keep the momentum going with consistent timing.";
    }
    return _motivationalQuotes[random.nextInt(_motivationalQuotes.length)];
  }

  String _getLowCompletionSuggestion(Random random) {
    final suggestions = [
      "Focus on your 1-2 most important habits today",
      "Try habit stacking - link new habits to existing routines",
      "Set up reminders and remove obstacles for your habits",
      "Start smaller - reduce habit duration or frequency",
      "Review your why - reconnect with your habit purposes",
    ];
    return suggestions[random.nextInt(suggestions.length)];
  }

  String _getNewHabitSuggestion(Random random) {
    return _habitSuggestions[random.nextInt(_habitSuggestions.length)];
  }

  String _getMotivationalSuggestion(Random random) {
    return _motivationalQuotes[random.nextInt(_motivationalQuotes.length)];
  }

  String _getGeneralSuggestion(Random random) {
    final suggestions = [
      "Remember: Progress, not perfection, is the goal",
      "Celebrate small wins - they build big momentum",
      "Your future self will thank you for showing up today",
      "Consistency beats intensity every single time",
      "You're stronger than your excuses",
    ];
    return suggestions[random.nextInt(suggestions.length)];
  }
}
