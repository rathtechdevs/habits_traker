import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// Mock habit data provider for web version
class Habit {
  final String id;
  final String title;
  final String icon;
  final int streak;
  final Color color;
  final List<String> schedule;
  final bool isCompleted;
  final String difficulty;

  Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.streak,
    required this.color,
    required this.schedule,
    this.isCompleted = false,
    this.difficulty = 'Medium',
  });

  Habit copyWith({
    String? id,
    String? title,
    String? icon,
    int? streak,
    Color? color,
    List<String>? schedule,
    bool? isCompleted,
    String? difficulty,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      streak: streak ?? this.streak,
      color: color ?? this.color,
      schedule: schedule ?? this.schedule,
      isCompleted: isCompleted ?? this.isCompleted,
      difficulty: difficulty ?? this.difficulty,
    );
  }
}

class HabitState {
  final List<Habit> habits;
  final bool isLoading;
  final String? error;

  HabitState({
    required this.habits,
    this.isLoading = false,
    this.error,
  });

  HabitState copyWith({
    List<Habit>? habits,
    bool? isLoading,
    String? error,
  }) {
    return HabitState(
      habits: habits ?? this.habits,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  List<Habit> get activeHabits => habits.where((h) => !h.isCompleted).toList();
  int get totalHabits => habits.length;
  int get completedToday => habits.where((h) => h.isCompleted).length;
}

class HabitNotifier extends StateNotifier<HabitState> {
  HabitNotifier() : super(HabitState(habits: _mockHabits));

  static final List<Habit> _mockHabits = [
    Habit(
      id: '1',
      title: 'Morning Meditation',
      icon: '🧘',
      streak: 7,
      color: const Color(0xFF00FFFF),
      schedule: ['Mon', 'Wed', 'Fri'],
      difficulty: 'Easy',
    ),
    Habit(
      id: '2',
      title: 'Exercise',
      icon: '💪',
      streak: 5,
      color: const Color(0xFFFF00FF),
      schedule: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      difficulty: 'Hard',
    ),
    Habit(
      id: '3',
      title: 'Read Books',
      icon: '📚',
      streak: 12,
      color: const Color(0xFF00FF00),
      schedule: ['Tue', 'Thu', 'Sat'],
      difficulty: 'Medium',
    ),
    Habit(
      id: '4',
      title: 'Drink Water',
      icon: '💧',
      streak: 3,
      color: const Color(0xFFFFD700),
      schedule: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      difficulty: 'Easy',
    ),
    Habit(
      id: '5',
      title: 'Journal',
      icon: '✍️',
      streak: 8,
      color: const Color(0xFFFF6B6B),
      schedule: ['Sun'],
      difficulty: 'Medium',
    ),
  ];

  void toggleHabitCompletion(String habitId) {
    state = state.copyWith(
      habits: state.habits.map((habit) {
        if (habit.id == habitId) {
          return habit.copyWith(isCompleted: !habit.isCompleted);
        }
        return habit;
      }).toList(),
    );
  }

  void addHabit(Habit habit) {
    state = state.copyWith(
      habits: [...state.habits, habit],
    );
  }

  void updateHabit(String habitId, Habit updatedHabit) {
    state = state.copyWith(
      habits: state.habits.map((habit) {
        if (habit.id == habitId) {
          return updatedHabit;
        }
        return habit;
      }).toList(),
    );
  }

  void deleteHabit(String habitId) {
    state = state.copyWith(
      habits: state.habits.where((habit) => habit.id != habitId).toList(),
    );
  }

  void resetHabits() {
    state = state.copyWith(habits: _mockHabits);
  }
}

final habitProvider = StateNotifierProvider<HabitNotifier, HabitState>((ref) {
  return HabitNotifier();
});
