import '../core/utils/date_utils.dart' as date_utils;

class AnalyticsModel {
  final String id;
  final String userId;
  final int currentStreak;
  final int bestStreak;
  final double completionRate;
  final int totalHabits;
  final int activeHabits;
  final int totalTasksCompleted;
  final int totalTasksPending;
  final int totalXpEarned;
  final int currentLevel;
  final Map<String, int> weeklyCompletion; // Day: completion count
  final Map<String, int> monthlyCompletion; // Date: completion count
  final List<String> achievements;
  final DateTime lastUpdated;
  final DateTime createdAt;

  const AnalyticsModel({
    required this.id,
    required this.userId,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.completionRate = 0.0,
    this.totalHabits = 0,
    this.activeHabits = 0,
    this.totalTasksCompleted = 0,
    this.totalTasksPending = 0,
    this.totalXpEarned = 0,
    this.currentLevel = 1,
    this.weeklyCompletion = const {},
    this.monthlyCompletion = const {},
    this.achievements = const [],
    required this.lastUpdated,
    required this.createdAt,
  });

  factory AnalyticsModel.fromMap(Map<String, dynamic> data) {
    return AnalyticsModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      currentStreak: data['currentStreak'] ?? 0,
      bestStreak: data['bestStreak'] ?? 0,
      completionRate: (data['completionRate'] ?? 0.0).toDouble(),
      totalHabits: data['totalHabits'] ?? 0,
      activeHabits: data['activeHabits'] ?? 0,
      totalTasksCompleted: data['totalTasksCompleted'] ?? 0,
      totalTasksPending: data['totalTasksPending'] ?? 0,
      totalXpEarned: data['totalXpEarned'] ?? 0,
      currentLevel: data['currentLevel'] ?? 1,
      weeklyCompletion: Map<String, int>.from(data['weeklyCompletion'] ?? {}),
      monthlyCompletion: Map<String, int>.from(data['monthlyCompletion'] ?? {}),
      achievements: List<String>.from(data['achievements'] ?? []),
      lastUpdated: DateTime.parse(data['lastUpdated']),
      createdAt: DateTime.parse(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'completionRate': completionRate,
      'totalHabits': totalHabits,
      'activeHabits': activeHabits,
      'totalTasksCompleted': totalTasksCompleted,
      'totalTasksPending': totalTasksPending,
      'totalXpEarned': totalXpEarned,
      'currentLevel': currentLevel,
      'weeklyCompletion': weeklyCompletion,
      'monthlyCompletion': monthlyCompletion,
      'achievements': achievements,
      'lastUpdated': lastUpdated.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  AnalyticsModel copyWith({
    String? id,
    String? userId,
    int? currentStreak,
    int? bestStreak,
    double? completionRate,
    int? totalHabits,
    int? activeHabits,
    int? totalTasksCompleted,
    int? totalTasksPending,
    int? totalXpEarned,
    int? currentLevel,
    Map<String, int>? weeklyCompletion,
    Map<String, int>? monthlyCompletion,
    List<String>? achievements,
    DateTime? lastUpdated,
    DateTime? createdAt,
  }) {
    return AnalyticsModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      completionRate: completionRate ?? this.completionRate,
      totalHabits: totalHabits ?? this.totalHabits,
      activeHabits: activeHabits ?? this.activeHabits,
      totalTasksCompleted: totalTasksCompleted ?? this.totalTasksCompleted,
      totalTasksPending: totalTasksPending ?? this.totalTasksPending,
      totalXpEarned: totalXpEarned ?? this.totalXpEarned,
      currentLevel: currentLevel ?? this.currentLevel,
      weeklyCompletion: weeklyCompletion ?? this.weeklyCompletion,
      monthlyCompletion: monthlyCompletion ?? this.monthlyCompletion,
      achievements: achievements ?? this.achievements,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Update weekly completion data
  AnalyticsModel updateWeeklyCompletion(DateTime date, int completedCount) {
    final dayKey = date_utils.DateUtils.formatDate(date);
    final newWeeklyCompletion = Map<String, int>.from(weeklyCompletion);
    newWeeklyCompletion[dayKey] = completedCount;
    
    return copyWith(
      weeklyCompletion: newWeeklyCompletion,
      lastUpdated: DateTime.now(),
    );
  }

  /// Update monthly completion data
  AnalyticsModel updateMonthlyCompletion(DateTime date, int completedCount) {
    final dayKey = date_utils.DateUtils.formatDate(date);
    final newMonthlyCompletion = Map<String, int>.from(monthlyCompletion);
    newMonthlyCompletion[dayKey] = completedCount;
    
    return copyWith(
      monthlyCompletion: newMonthlyCompletion,
      lastUpdated: DateTime.now(),
    );
  }

  // Computed properties for analytics viewmodel
  int get totalXP => totalXpEarned;
  
  int get longestStreak => bestStreak;
  
  int get habitsCompleted => totalTasksCompleted;
  
  int get tasksCompleted => totalTasksCompleted;
  
  double get levelProgress {
    final xpForNextLevel = currentLevel * 100; // Simple progression
    final xpInCurrentLevel = totalXpEarned % 100;
    return xpInCurrentLevel / xpForNextLevel;
  }
  
  int get nextLevelXP => currentLevel * 100;
  
  int get currentLevelXP => totalXpEarned % 100;
  
  List<String> get badges => achievements;

  /// Get weekly completion data for the current week
  Map<String, int> getCurrentWeekData() {
    final now = DateTime.now();
    final weekDates = date_utils.DateUtils.getWeekDates(now);
    
    final Map<String, int> currentWeekData = {};
    for (DateTime date in weekDates) {
      final dateKey = date_utils.DateUtils.formatDate(date);
      currentWeekData[dateKey] = weeklyCompletion[dateKey] ?? 0;
    }
    
    return currentWeekData;
  }

  /// Get monthly completion data for the current month
  Map<String, int> getCurrentMonthData() {
    final now = DateTime.now();
    final monthDates = date_utils.DateUtils.getMonthDates(now);
    
    final Map<String, int> currentMonthData = {};
    for (DateTime date in monthDates) {
      final dateKey = date_utils.DateUtils.formatDate(date);
      currentMonthData[dateKey] = monthlyCompletion[dateKey] ?? 0;
    }
    
    return currentMonthData;
  }

  /// Calculate completion rate for a specific period
  double getCompletionRateForPeriod(Map<String, int> completionData) {
    if (completionData.isEmpty) return 0.0;
    
    final totalCompleted = completionData.values.fold(0, (sum, count) => sum + count);
    final totalPossible = completionData.length * activeHabits;
    
    return totalPossible > 0 ? totalCompleted / totalPossible : 0.0;
  }

  /// Get best day of week for completions
  String getBestDayOfWeek() {
    if (weeklyCompletion.isEmpty) return 'No data';
    
    final dayCompletions = <String, int>{};
    for (String entry in weeklyCompletion.keys) {
      final date = DateTime.parse(entry);
      final dayName = date_utils.DateUtils.getDayName(date.weekday);
      dayCompletions[dayName] = (dayCompletions[dayName] ?? 0) + weeklyCompletion[entry]!;
    }
    
    if (dayCompletions.isEmpty) return 'No data';
    
    final bestDay = dayCompletions.entries.reduce((a, b) => a.value > b.value ? a : b);
    return bestDay.key;
  }

  /// Get completion trend (improving, declining, stable)
  String getCompletionTrend() {
    final weekData = getCurrentWeekData();
    if (weekData.length < 2) return 'stable';
    
    final dates = weekData.keys.toList()..sort();
    final firstHalf = dates.take(dates.length ~/ 2);
    final secondHalf = dates.skip(dates.length ~/ 2);
    
    final firstHalfAvg = firstHalf.isEmpty ? 0 : 
        firstHalf.map((date) => weekData[date] ?? 0).reduce((a, b) => a + b) / firstHalf.length;
    final secondHalfAvg = secondHalf.isEmpty ? 0 :
        secondHalf.map((date) => weekData[date] ?? 0).reduce((a, b) => a + b) / secondHalf.length;
    
    final difference = secondHalfAvg - firstHalfAvg;
    
    if (difference > 0.5) return 'improving';
    if (difference < -0.5) return 'declining';
    return 'stable';
  }

  /// Check if user has earned a new achievement
  bool hasAchievement(String achievementId) {
    return achievements.contains(achievementId);
  }

  /// Add achievement
  AnalyticsModel addAchievement(String achievementId) {
    if (hasAchievement(achievementId)) return this;
    
    return copyWith(
      achievements: [...achievements, achievementId],
      lastUpdated: DateTime.now(),
    );
  }

  /// Get discipline score (0-100)
  double get disciplineScore {
    final streakScore = (currentStreak / 30.0).clamp(0.0, 1.0) * 30; // Max 30 points
    final completionScore = completionRate * 40; // Max 40 points
    final consistencyScore = activeHabits > 0 ? (totalTasksCompleted / (totalTasksCompleted + totalTasksPending)) * 30 : 0; // Max 30 points
    
    return (streakScore + completionScore + consistencyScore).clamp(0.0, 100.0);
  }

  /// Get motivational message based on performance
  String getMotivationalMessage() {
    final score = disciplineScore;
    
    if (score >= 80) {
      return "Outstanding performance! You're a discipline master! 🚀";
    } else if (score >= 60) {
      return "Great progress! Keep pushing your limits! 💪";
    } else if (score >= 40) {
      return "You're building momentum. Stay consistent! 📈";
    } else if (score >= 20) {
      return "Every journey starts with a single step. Keep going! 🌱";
    } else {
      return "Don't give up! Small steps lead to big changes! 🌟";
    }
  }

  @override
  String toString() {
    return 'AnalyticsModel(userId: $userId, currentStreak: $currentStreak, completionRate: $completionRate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AnalyticsModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
