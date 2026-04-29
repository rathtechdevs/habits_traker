import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/firestore_service.dart';
import '../../../models/analytics_model.dart';
import '../../../models/habit_model.dart';
import '../../../models/task_model.dart';
import '../../../core/utils/date_utils.dart' as date_utils;

// Provider for FirestoreService
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// Analytics state enum
enum AnalyticsState {
  initial,
  loading,
  loaded,
  updating,
  error,
}

// Analytics viewmodel state
class AnalyticsViewModelState {
  final AnalyticsState state;
  final AnalyticsModel? analytics;
  final Map<String, dynamic> habitPerformance;
  final Map<String, dynamic> completionStats;
  final String? errorMessage;

  const AnalyticsViewModelState({
    this.state = AnalyticsState.initial,
    this.analytics,
    this.habitPerformance = const {},
    this.completionStats = const {},
    this.errorMessage,
  });

  AnalyticsViewModelState copyWith({
    AnalyticsState? state,
    AnalyticsModel? analytics,
    Map<String, dynamic>? habitPerformance,
    Map<String, dynamic>? completionStats,
    String? errorMessage,
  }) {
    return AnalyticsViewModelState(
      state: state ?? this.state,
      analytics: analytics ?? this.analytics,
      habitPerformance: habitPerformance ?? this.habitPerformance,
      completionStats: completionStats ?? this.completionStats,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Analytics viewmodel provider
final analyticsViewModelProvider = StateNotifierProvider<AnalyticsViewModel, AnalyticsViewModelState>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return AnalyticsViewModel(firestoreService);
});

class AnalyticsViewModel extends StateNotifier<AnalyticsViewModelState> {
  final FirestoreService _firestoreService;

  AnalyticsViewModel(this._firestoreService) : super(const AnalyticsViewModelState()) {
    _loadAnalytics();
  }

  // Load analytics data
  Future<void> _loadAnalytics() async {
    try {
      state = state.copyWith(state: AnalyticsState.loading);
      
      // Listen to analytics updates
      _firestoreService.getUserAnalytics().listen((analytics) {
        state = state.copyWith(
          state: AnalyticsState.loaded,
          analytics: analytics,
        );
        
        // Load additional data
        _loadAdditionalData();
      });
    } catch (e) {
      state = state.copyWith(
        state: AnalyticsState.error,
        errorMessage: 'Failed to load analytics: $e',
      );
    }
  }

  // Load additional analytics data
  Future<void> _loadAdditionalData() async {
    try {
      // Get completion statistics
      final completionStats = await _firestoreService.getCompletionStats();
      
      state = state.copyWith(
        completionStats: completionStats,
      );
    } catch (e) {
      // Log error but don't fail the entire load
      print('Failed to load additional analytics data: $e');
    }
  }

  // Update analytics
  Future<void> updateAnalytics(AnalyticsModel analytics) async {
    try {
      state = state.copyWith(state: AnalyticsState.updating);

      await _firestoreService.updateAnalytics(analytics);
      
      state = state.copyWith(state: AnalyticsState.loaded);
    } catch (e) {
      state = state.copyWith(
        state: AnalyticsState.error,
        errorMessage: 'Failed to update analytics: $e',
      );
    }
  }

  // Get habit performance data
  Future<Map<String, dynamic>> getHabitPerformance(String habitId) async {
    try {
      return await _firestoreService.getHabitPerformance(habitId);
    } catch (e) {
      print('Failed to get habit performance: $e');
      return {};
    }
  }

  // Update weekly completion data
  Future<void> updateWeeklyCompletion(DateTime date, int completedCount) async {
    try {
      final analytics = state.analytics;
      if (analytics == null) return;

      final updatedAnalytics = analytics.updateWeeklyCompletion(date, completedCount);
      await updateAnalytics(updatedAnalytics);
    } catch (e) {
      state = state.copyWith(
        state: AnalyticsState.error,
        errorMessage: 'Failed to update weekly completion: $e',
      );
    }
  }

  // Update monthly completion data
  Future<void> updateMonthlyCompletion(DateTime date, int completedCount) async {
    try {
      final analytics = state.analytics;
      if (analytics == null) return;

      final updatedAnalytics = analytics.updateMonthlyCompletion(date, completedCount);
      await updateAnalytics(updatedAnalytics);
    } catch (e) {
      state = state.copyWith(
        state: AnalyticsState.error,
        errorMessage: 'Failed to update monthly completion: $e',
      );
    }
  }

  // Calculate and update streaks
  Future<void> updateStreaks(List<DateTime> completedDates) async {
    try {
      final analytics = state.analytics;
      if (analytics == null) return;

      final currentStreak = date_utils.DateUtils.calculateStreak(completedDates);
      
      final updatedAnalytics = analytics.copyWith(
        currentStreak: currentStreak,
        bestStreak: currentStreak > analytics.bestStreak ? currentStreak : analytics.bestStreak,
        lastUpdated: DateTime.now(),
      );

      await updateAnalytics(updatedAnalytics);
    } catch (e) {
      state = state.copyWith(
        state: AnalyticsState.error,
        errorMessage: 'Failed to update streaks: $e',
      );
    }
  }

  // Add achievement
  Future<void> addAchievement(String achievementId) async {
    try {
      final analytics = state.analytics;
      if (analytics == null) return;

      if (!analytics.hasAchievement(achievementId)) {
        final updatedAnalytics = analytics.addAchievement(achievementId);
        await updateAnalytics(updatedAnalytics);
      }
    } catch (e) {
      state = state.copyWith(
        state: AnalyticsState.error,
        errorMessage: 'Failed to add achievement: $e',
      );
    }
  }

  // Get weekly chart data
  List<Map<String, dynamic>> getWeeklyChartData() {
    final analytics = state.analytics;
    if (analytics == null) return [];

    final weekData = analytics.getCurrentWeekData();
    final chartData = <Map<String, dynamic>>[];

    for (int i = 0; i < 7; i++) {
      final date = DateTime.now().subtract(Duration(days: 6 - i));
      final dateKey = date_utils.DateUtils.formatDate(date);
      final completedCount = weekData[dateKey] ?? 0;

      chartData.add({
        'day': date_utils.DateUtils.getShortDayName(date.weekday),
        'date': date,
        'completed': completedCount,
        'planned': analytics.activeHabits, // This would come from actual habit data
      });
    }

    return chartData;
  }

  // Get monthly chart data
  List<Map<String, dynamic>> getMonthlyChartData() {
    final analytics = state.analytics;
    if (analytics == null) return [];

    final monthData = analytics.getCurrentMonthData();
    final chartData = <Map<String, dynamic>>[];

    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(now.year, now.month, day);
      final dateKey = date_utils.DateUtils.formatDate(date);
      final completedCount = monthData[dateKey] ?? 0;

      chartData.add({
        'day': day.toString(),
        'date': date,
        'completed': completedCount,
        'planned': analytics.activeHabits, // This would come from actual habit data
      });
    }

    return chartData;
  }

  // Get completion trends
  Map<String, dynamic> getCompletionTrends() {
    final analytics = state.analytics;
    if (analytics == null) return {};

    final weekData = analytics.getCurrentWeekData();
    final monthData = analytics.getCurrentMonthData();

    // Calculate weekly trend
    final weekValues = weekData.values.toList();
    final weekTrend = _calculateTrend(weekValues);

    // Calculate monthly trend
    final monthValues = monthData.values.toList();
    final monthTrend = _calculateTrend(monthValues);

    return {
      'weeklyTrend': weekTrend,
      'monthlyTrend': monthTrend,
      'bestDay': analytics.getBestDayOfWeek(),
      'completionTrend': analytics.getCompletionTrend(),
    };
  }

  // Calculate trend direction
  String _calculateTrend(List<int> values) {
    if (values.length < 2) return 'stable';

    final firstHalf = values.take(values.length ~/ 2).toList();
    final secondHalf = values.skip(values.length ~/ 2).toList();

    final firstAvg = firstHalf.isEmpty ? 0 : firstHalf.reduce((a, b) => a + b) / firstHalf.length;
    final secondAvg = secondHalf.isEmpty ? 0 : secondHalf.reduce((a, b) => a + b) / secondHalf.length;

    final difference = secondAvg - firstAvg;

    if (difference > 0.5) return 'improving';
    if (difference < -0.5) return 'declining';
    return 'stable';
  }

  // Get achievements progress
  Map<String, dynamic> getAchievementsProgress() {
    final analytics = state.analytics;
    if (analytics == null) return {};

    final achievements = analytics.achievements;
    final currentStreak = analytics.currentStreak;
    final totalXp = analytics.totalXpEarned;

    return {
      'firstHabit': achievements.contains('first_habit'),
      'weekStreak': achievements.contains('week_streak') || currentStreak >= 7,
      'monthStreak': achievements.contains('month_streak') || currentStreak >= 30,
      'hundredStreak': achievements.contains('hundred_streak') || currentStreak >= 100,
      'level10': achievements.contains('level_10') || analytics.currentLevel >= 10,
      'level25': achievements.contains('level_25') || analytics.currentLevel >= 25,
      'level50': achievements.contains('level_50') || analytics.currentLevel >= 50,
      'xp1000': achievements.contains('xp_1000') || totalXp >= 1000,
      'xp5000': achievements.contains('xp_5000') || totalXp >= 5000,
      'xp10000': achievements.contains('xp_10000') || totalXp >= 10000,
    };
  }

  // Get motivational insights
  List<String> getMotivationalInsights() {
    final analytics = state.analytics;
    if (analytics == null) return [];

    final insights = <String>[];
    final score = analytics.disciplineScore;

    // Discipline score insights
    if (score >= 80) {
      insights.add("Outstanding discipline! You're in the top tier of habit masters!");
    } else if (score >= 60) {
      insights.add("Great progress! Your consistency is paying off!");
    } else if (score >= 40) {
      insights.add("You're building momentum. Keep pushing forward!");
    } else {
      insights.add("Every day is a new opportunity to grow!");
    }

    // Streak insights
    if (analytics.currentStreak >= 30) {
      insights.add("Incredible! A 30+ day streak shows amazing commitment!");
    } else if (analytics.currentStreak >= 7) {
      insights.add("A week-long streak! You're building a great habit!");
    } else if (analytics.currentStreak >= 3) {
      insights.add("Three days strong! Keep the momentum going!");
    }

    // Completion rate insights
    if (analytics.completionRate >= 0.8) {
      insights.add("80%+ completion rate! You're crushing it!");
    } else if (analytics.completionRate >= 0.6) {
      insights.add("Good consistency! Room to grow even more!");
    }

    return insights;
  }

  // Get performance summary
  Map<String, dynamic> getPerformanceSummary() {
    final analytics = state.analytics;
    if (analytics == null) return {};

    return {
      'disciplineScore': analytics.disciplineScore,
      'motivationalMessage': analytics.getMotivationalMessage(),
      'currentStreak': analytics.currentStreak,
      'bestStreak': analytics.bestStreak,
      'completionRate': analytics.completionRate,
      'totalHabits': analytics.totalHabits,
      'activeHabits': analytics.activeHabits,
      'totalTasksCompleted': analytics.totalTasksCompleted,
      'totalXpEarned': analytics.totalXpEarned,
      'currentLevel': analytics.currentLevel,
      'achievements': analytics.achievements.length,
      'trend': analytics.getCompletionTrend(),
      'bestDay': analytics.getBestDayOfWeek(),
    };
  }

  // Clear error state
  void clearError() {
    state = state.copyWith(
      state: AnalyticsState.loaded,
      errorMessage: null,
    );
  }

  // Refresh analytics
  Future<void> refresh() async {
    await _loadAnalytics();
  }

  // Get loading state
  bool get isLoading => state.state == AnalyticsState.loading || 
                        state.state == AnalyticsState.updating;

  // Get error message
  String? get errorMessage => state.errorMessage;

  // Get analytics data
  AnalyticsModel? get analytics => state.analytics;

  // Get habit performance
  Map<String, dynamic> get habitPerformance => state.habitPerformance;

  // Get completion stats
  Map<String, dynamic> get completionStats => state.completionStats;
}

// Stream provider for analytics
final analyticsStreamProvider = StreamProvider<AnalyticsModel>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getUserAnalytics();
});

// Provider for performance summary
final performanceSummaryProvider = Provider<Map<String, dynamic>>((ref) {
  final analyticsState = ref.watch(analyticsViewModelProvider);
  return analyticsState.getPerformanceSummary();
});

// Provider for weekly chart data
final weeklyChartDataProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final analyticsState = ref.watch(analyticsViewModelProvider);
  return analyticsState.getWeeklyChartData();
});

// Provider for monthly chart data
final monthlyChartDataProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final analyticsState = ref.watch(analyticsViewModelProvider);
  return analyticsState.getMonthlyChartData();
});

// Provider for achievements progress
final achievementsProgressProvider = Provider<Map<String, dynamic>>((ref) {
  final analyticsState = ref.watch(analyticsViewModelProvider);
  return analyticsState.getAchievementsProgress();
});

// Provider for motivational insights
final motivationalInsightsProvider = Provider<List<String>>((ref) {
  final analyticsState = ref.watch(analyticsViewModelProvider);
  return analyticsState.getMotivationalInsights();
});
