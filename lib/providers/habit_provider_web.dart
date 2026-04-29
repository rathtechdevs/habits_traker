import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// Web-compatible habit data provider using mock data
class Habit {
  final String id;
  final String title;
  final String icon;
  final int streak;
  final Color color;
  final List<String> schedule;
  final bool isCompleted;
  final String difficulty;
  final DateTime createdAt;
  final String userId;

  Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.streak,
    required this.color,
    required this.schedule,
    this.isCompleted = false,
    this.difficulty = 'Medium',
    required this.createdAt,
    required this.userId,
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
    DateTime? createdAt,
    String? userId,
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
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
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
  HabitNotifier() : super(HabitState(habits: [], isLoading: false));

  Future<void> loadHabits() async {
    try {
      state = state.copyWith(isLoading: true);
      
      // Simulate loading delay
      await Future.delayed(const Duration(seconds: 1));
      
      final mockHabits = [
        Habit(
          id: '1',
          title: 'Morning Meditation',
          icon: '🧘',
          streak: 7,
          color: const Color(0xFF00FFFF),
          schedule: ['Mon', 'Wed', 'Fri'],
          difficulty: 'Easy',
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
          userId: 'demo_user',
        ),
        Habit(
          id: '2',
          title: 'Exercise',
          icon: '💪',
          streak: 5,
          color: const Color(0xFFFF00FF),
          schedule: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          difficulty: 'Hard',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          userId: 'demo_user',
        ),
        Habit(
          id: '3',
          title: 'Read Books',
          icon: '📚',
          streak: 12,
          color: const Color(0xFF00FF00),
          schedule: ['Tue', 'Thu', 'Sat'],
          difficulty: 'Medium',
          createdAt: DateTime.now().subtract(const Duration(days: 12)),
          userId: 'demo_user',
        ),
        Habit(
          id: '4',
          title: 'Drink Water',
          icon: '💧',
          streak: 3,
          color: const Color(0xFFFFD700),
          schedule: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          difficulty: 'Easy',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          userId: 'demo_user',
        ),
        Habit(
          id: '5',
          title: 'Journal',
          icon: '✍️',
          streak: 8,
          color: const Color(0xFFFF6B6B),
          schedule: ['Sun'],
          difficulty: 'Medium',
          createdAt: DateTime.now().subtract(const Duration(days: 8)),
          userId: 'demo_user',
        ),
      ];
      
      state = state.copyWith(habits: mockHabits, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> toggleHabitCompletion(String habitId) async {
    try {
      state = state.copyWith(
        habits: state.habits.map((habit) {
          if (habit.id == habitId) {
            final wasCompleted = habit.isCompleted;
            final newStreak = !habit.isCompleted ? habit.streak + 1 : habit.streak;
            return habit.copyWith(
              isCompleted: !habit.isCompleted,
              streak: newStreak,
            );
          }
          return habit;
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> addHabit(Habit habit) async {
    try {
      final newHabit = habit.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        userId: 'demo_user',
      );
      
      state = state.copyWith(
        habits: [...state.habits, newHabit],
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateHabit(String habitId, Habit updatedHabit) async {
    try {
      state = state.copyWith(
        habits: state.habits.map((habit) {
          if (habit.id == habitId) {
            return updatedHabit;
          }
          return habit;
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteHabit(String habitId) async {
    try {
      state = state.copyWith(
        habits: state.habits.where((habit) => habit.id != habitId).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final habitProviderWeb = StateNotifierProvider<HabitNotifier, HabitState>((ref) {
  return HabitNotifier();
});
