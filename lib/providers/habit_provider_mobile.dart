import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

// Firebase habit data provider for mobile platforms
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

  factory Habit.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Habit(
      id: doc.id,
      title: data['title'] ?? '',
      icon: data['icon'] ?? '📌',
      streak: data['streak'] ?? 0,
      color: Color(data['color'] ?? 0xFF00FFFF),
      schedule: List<String>.from(data['schedule'] ?? []),
      isCompleted: data['isCompleted'] ?? false,
      difficulty: data['difficulty'] ?? 'Medium',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'icon': icon,
      'streak': streak,
      'color': color.value,
      'schedule': schedule,
      'isCompleted': isCompleted,
      'difficulty': difficulty,
      'createdAt': Timestamp.fromDate(createdAt),
      'userId': userId,
    };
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

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _ensureUser() async {
    if (_auth.currentUser == null) {
      // For demo purposes, create a mock user
      // In production, you'd redirect to login
      await _auth.signInAnonymously();
    }
  }

  Future<void> loadHabits() async {
    try {
      state = state.copyWith(isLoading: true);
      await _ensureUser();
      
      final userId = _auth.currentUser!.uid;
      final snapshot = await _firestore
          .collection('habits')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      
      final habits = snapshot.docs
          .map((doc) => Habit.fromFirestore(doc))
          .toList();
      
      state = state.copyWith(habits: habits, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> toggleHabitCompletion(String habitId) async {
    try {
      final habit = state.habits.firstWhere((h) => h.id == habitId);
      final wasCompleted = habit.isCompleted;
      final newStreak = !habit.isCompleted ? habit.streak + 1 : habit.streak;
      final updatedHabit = habit.copyWith(
        isCompleted: !habit.isCompleted,
        streak: newStreak,
      );
      
      await _firestore
          .collection('habits')
          .doc(habitId)
          .update(updatedHabit.toFirestore());
      
      // Update local state
      state = state.copyWith(
        habits: state.habits.map((h) {
          if (h.id == habitId) {
            return updatedHabit;
          }
          return h;
        }).toList(),
      );
      
      // Send notifications for streak milestones
      if (!wasCompleted) {
        // Check for streak milestones
        if (newStreak == 7 || newStreak == 30 || newStreak == 100 || newStreak % 50 == 0) {
          await NotificationService().showStreakMilestoneNotification(
            streak: newStreak,
            habitTitle: habit.title,
          );
        }
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> addHabit(Habit habit) async {
    try {
      await _ensureUser();
      
      final newHabit = habit.copyWith(
        userId: _auth.currentUser!.uid,
        createdAt: DateTime.now(),
      );
      
      final docRef = await _firestore.collection('habits').add(newHabit.toFirestore());
      final createdHabit = newHabit.copyWith(id: docRef.id);
      
      state = state.copyWith(
        habits: [...state.habits, createdHabit],
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateHabit(String habitId, Habit updatedHabit) async {
    try {
      await _firestore
          .collection('habits')
          .doc(habitId)
          .update(updatedHabit.toFirestore());
      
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
      await _firestore.collection('habits').doc(habitId).delete();
      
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

final habitProviderMobile = StateNotifierProvider<HabitNotifier, HabitState>((ref) {
  return HabitNotifier();
});
