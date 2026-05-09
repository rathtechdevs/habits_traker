import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';

enum HabitDifficulty {
  easy('Easy', 10),
  medium('Medium', 20),
  hard('Hard', 30);

  const HabitDifficulty(this.displayName, this.xpValue);

  final String displayName;
  final int xpValue;

  static HabitDifficulty fromString(String value) {
    return HabitDifficulty.values.firstWhere(
      (difficulty) => difficulty.displayName == value,
      orElse: () => HabitDifficulty.medium,
    );
  }
}

class HabitModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final List<int> selectedDays; // 1-7 (Monday-Sunday)
  final TimeOfDay reminderTime;
  final HabitDifficulty difficulty;
  final String? icon;
  final Color color;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int streak;
  final int bestStreak;
  final int totalCompletions;
  final DateTime? lastCompletedAt;

  const HabitModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.selectedDays,
    required this.reminderTime,
    this.difficulty = HabitDifficulty.medium,
    this.icon,
    this.color = const Color(0xFF00FFFF),
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.streak = 0,
    this.bestStreak = 0,
    this.totalCompletions = 0,
    this.lastCompletedAt,
  });

  factory HabitModel.fromMap(Map<String, dynamic> data) {
    return HabitModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'],
      selectedDays: List<int>.from(data['selectedDays'] ?? []),
      reminderTime: TimeOfDay(
        hour: data['reminderTime']['hour'] ?? 9,
        minute: data['reminderTime']['minute'] ?? 0,
      ),
      difficulty: HabitDifficulty.fromString(data['difficulty'] ?? 'Medium'),
      icon: data['icon'],
      color: Color(data['color'] ?? 0xFF00FFFF),
      isActive: data['isActive'] ?? true,
      createdAt: DateTime.parse(data['createdAt']),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'])
          : null,
      streak: data['streak'] ?? 0,
      bestStreak: data['bestStreak'] ?? 0,
      totalCompletions: data['totalCompletions'] ?? 0,
      lastCompletedAt: data['lastCompletedAt'] != null
          ? DateTime.parse(data['lastCompletedAt'])
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'selectedDays': selectedDays,
      'reminderTime': {
        'hour': reminderTime.hour,
        'minute': reminderTime.minute,
      },
      'difficulty': difficulty.displayName,
      'icon': icon,
      'color': color.value,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt != null ? updatedAt!.toIso8601String() : null,
      'streak': streak,
      'bestStreak': bestStreak,
      'totalCompletions': totalCompletions,
      'lastCompletedAt': lastCompletedAt != null
          ? lastCompletedAt!.toIso8601String()
          : null,
    };
  }

  HabitModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    List<int>? selectedDays,
    TimeOfDay? reminderTime,
    HabitDifficulty? difficulty,
    String? icon,
    Color? color,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? streak,
    int? bestStreak,
    int? totalCompletions,
    DateTime? lastCompletedAt,
  }) {
    return HabitModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      selectedDays: selectedDays ?? this.selectedDays,
      reminderTime: reminderTime ?? this.reminderTime,
      difficulty: difficulty ?? this.difficulty,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      totalCompletions: totalCompletions ?? this.totalCompletions,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
    );
  }

  // Computed properties
  bool get isCompletedToday {
    if (lastCompletedAt == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final completedDate = DateTime(
      lastCompletedAt!.year,
      lastCompletedAt!.month,
      lastCompletedAt!.day,
    );

    return completedDate.isAtSameMomentAs(today);
  }

  /// Check if habit is scheduled for today
  bool isScheduledForToday() {
    return selectedDays.contains(DateTime.now().weekday);
  }

  /// Check if habit is scheduled for a specific day
  bool isScheduledForDay(DateTime date) {
    return selectedDays.contains(date.weekday);
  }

  /// Check if reminder time has passed for today
  bool isReminderTimePassed() {
    final now = DateTime.now();
    final reminderDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      reminderTime.hour,
      reminderTime.minute,
    );
    return now.isAfter(reminderDateTime);
  }

  /// Get next reminder time
  DateTime getNextReminderTime() {
    final now = DateTime.now();
    DateTime nextReminder = DateTime(
      now.year,
      now.month,
      now.day,
      reminderTime.hour,
      reminderTime.minute,
    );

    // If today's reminder time has passed, find next scheduled day
    if (nextReminder.isBefore(now)) {
      for (int i = 1; i <= 7; i++) {
        final checkDate = now.add(Duration(days: i));
        if (selectedDays.contains(checkDate.weekday)) {
          nextReminder = DateTime(
            checkDate.year,
            checkDate.month,
            checkDate.day,
            reminderTime.hour,
            reminderTime.minute,
          );
          break;
        }
      }
    }

    return nextReminder;
  }

  /// Mark habit as completed and update streak
  /// graceHours: If > 0, allows streak continuation even if missed by this many hours
  HabitModel markCompleted({int graceHours = 0}) {
    final now = DateTime.now();
    int newStreak = streak;
    int newBestStreak = bestStreak;

    // Check if last completion was yesterday to continue streak
    if (lastCompletedAt != null) {
      final yesterday = now.subtract(const Duration(days: 1));
      final graceBoundary = now.subtract(Duration(hours: graceHours));

      if (DateUtils.isSameDay(lastCompletedAt!, yesterday)) {
        // Completed yesterday - continue streak
        newStreak++;
      } else if (!DateUtils.isSameDay(lastCompletedAt!, now)) {
        // Missed a day, but check if within grace period
        if (lastCompletedAt!.isAfter(graceBoundary)) {
          // Within grace period - continue streak
          newStreak++;
        } else {
          // Reset streak if missed a day
          newStreak = 1;
        }
      }
    } else {
      newStreak = 1;
    }

    if (newStreak > newBestStreak) {
      newBestStreak = newStreak;
    }

    return copyWith(
      streak: newStreak,
      bestStreak: newBestStreak,
      totalCompletions: totalCompletions + 1,
      lastCompletedAt: now,
      updatedAt: now,
    );
  }

  /// Get completion rate for a date range
  double getCompletionRate(
    List<DateTime> completedDates,
    List<DateTime> dateRange,
  ) {
    if (dateRange.isEmpty) return 0.0;

    int scheduledCount = 0;
    int completedCount = 0;

    for (DateTime date in dateRange) {
      if (isScheduledForDay(date)) {
        scheduledCount++;
        if (completedDates.any(
          (completedDate) => DateUtils.isSameDay(completedDate, date),
        )) {
          completedCount++;
        }
      }
    }

    return scheduledCount > 0 ? completedCount / scheduledCount : 0.0;
  }

  /// Get days of week as strings
  List<String> getSelectedDaysAsStrings() {
    return selectedDays.map((day) => DateUtils.getDayName(day)).toList();
  }

  /// Set selected days from strings
  HabitModel setSelectedDaysFromStrings(List<String> dayNames) {
    final dayIndices = dayNames
        .map((day) => DateUtils.getDayIndex(day))
        .where((index) => index > 0)
        .toList();
    return copyWith(selectedDays: dayIndices);
  }

  @override
  String toString() {
    return 'HabitModel(id: $id, title: $title, difficulty: $difficulty, streak: $streak)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HabitModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Need to import DateUtils for the model to work
class DateUtils {
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  static String getDayName(int dayIndex) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[dayIndex - 1];
  }

  static int getDayIndex(String dayName) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days.indexOf(dayName) + 1;
  }
}
