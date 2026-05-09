import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/firestore_service.dart';
import '../../../models/task_model.dart';
import '../../../models/habit_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart' as date_utils;
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../habits/viewmodels/habit_viewmodel.dart';
import '../../../providers/weekly_challenge_provider.dart';

// Provider for FirestoreService
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// Task state enum
enum TaskState {
  initial,
  loading,
  loaded,
  completing,
  updating,
  deleting,
  error,
}

// Task viewmodel state
class TaskViewModelState {
  final TaskState state;
  final List<TaskModel> todayTasks;
  final List<TaskModel> allTasks;
  final String? errorMessage;

  const TaskViewModelState({
    this.state = TaskState.initial,
    this.todayTasks = const [],
    this.allTasks = const [],
    this.errorMessage,
  });

  // Computed properties
  bool get isLoading => state == TaskState.loading;

  // Computed properties
  List<TaskModel> get completedTodayTasks =>
      todayTasks.where((task) => task.completed).toList();

  List<TaskModel> get pendingTodayTasks =>
      todayTasks.where((task) => !task.completed).toList();

  List<TaskModel> get overdueTasks {
    final now = DateTime.now();
    return todayTasks
        .where((task) => !task.completed && task.dueDate.isBefore(now))
        .toList();
  }

  double get todayCompletionRate {
    if (todayTasks.isEmpty) return 0.0;
    return completedTodayTasks.length / todayTasks.length;
  }

  int get todayXPEarned {
    return completedTodayTasks.fold(0, (sum, task) => sum + task.xpValue)
        as int;
  }

  // Methods for analytics
  Map<String, dynamic> getWeeklyStats() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekTasks = allTasks
        .where(
          (task) =>
              task.date.isAfter(weekStart.subtract(const Duration(days: 1))),
        )
        .toList();

    return {
      'total': weekTasks.length,
      'completed': weekTasks.where((t) => t.completed).length,
      'xp':
          weekTasks
                  .where((t) => t.completed)
                  .fold(0, (sum, t) => sum + t.xpValue)
              as int,
    };
  }

  Map<String, dynamic> getMonthlyStats() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthTasks = allTasks
        .where(
          (task) =>
              task.date.isAfter(monthStart.subtract(const Duration(days: 1))),
        )
        .toList();

    return {
      'total': monthTasks.length,
      'completed': monthTasks.where((t) => t.completed).length,
      'xp':
          monthTasks
                  .where((t) => t.completed)
                  .fold(0, (sum, t) => sum + t.xpValue)
              as int,
    };
  }

  List<Map<String, dynamic>> getLast7DaysData() {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      final dayTasks = allTasks
          .where(
            (task) =>
                task.date.year == date.year &&
                task.date.month == date.month &&
                task.date.day == date.day,
          )
          .toList();

      return {
        'date': date,
        'total': dayTasks.length,
        'completed': dayTasks.where((t) => t.completed).length,
      };
    });
  }

  TaskViewModelState copyWith({
    TaskState? state,
    List<TaskModel>? todayTasks,
    List<TaskModel>? allTasks,
    String? errorMessage,
  }) {
    return TaskViewModelState(
      state: state ?? this.state,
      todayTasks: todayTasks ?? this.todayTasks,
      allTasks: allTasks ?? this.allTasks,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Task viewmodel provider
final taskViewModelProvider =
    StateNotifierProvider<TaskViewModel, TaskViewModelState>((ref) {
      final firestoreService = ref.watch(firestoreServiceProvider);
      return TaskViewModel(firestoreService, ref);
    });

class TaskViewModel extends StateNotifier<TaskViewModelState> {
  final FirestoreService _firestoreService;
  final Ref _ref;

  TaskViewModel(this._firestoreService, this._ref)
    : super(const TaskViewModelState()) {
    _loadTasks();
  }

  // Load tasks
  Future<void> _loadTasks() async {
    try {
      state = state.copyWith(state: TaskState.loading);

      // Load today's tasks
      _firestoreService.getTodayTasks().listen((todayTasks) {
        state = state.copyWith(state: TaskState.loaded, todayTasks: todayTasks);
      });

      // Load all tasks for the current month
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);

      _firestoreService.getTasksForDateRange(startOfMonth, endOfMonth).listen((
        allTasks,
      ) {
        state = state.copyWith(state: TaskState.loaded, allTasks: allTasks);
      });
    } catch (e) {
      state = state.copyWith(
        state: TaskState.error,
        errorMessage: 'Failed to load tasks: $e',
      );
    }
  }

  // Award daily streak maintenance bonus
  Future<void> awardDailyStreakBonus() async {
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) return;

      final habitState = _ref.read(habitViewModelProvider);

      // Calculate total active streaks
      final activeStreaks = habitState.habits
          .where((h) => h.streak > 0 && h.isCompletedToday)
          .length;

      if (activeStreaks == 0) return;

      // Award +5 credits per active streak (capped at +50 daily)
      final streakCredits = (activeStreaks * 5).clamp(0, 50);

      _ref.read(authViewModelProvider.notifier).addCredits(streakCredits);

      debugPrint(
        'Awarded $streakCredits N-Credits for maintaining $activeStreaks streaks',
      );

      // Check for perfect day bonus
      _checkAndAwardPerfectDayBonus();
    } catch (e) {
      debugPrint('Error awarding streak bonus: $e');
    }
  }

  // Check if user had a perfect day and award bonus
  void _checkAndAwardPerfectDayBonus() {
    try {
      if (state.todayTasks.isEmpty) return;

      final completionRate = todayCompletionRate;
      if (completionRate >= 1.0) {
        // Perfect day! Award +50 N-Credits
        _ref.read(authViewModelProvider.notifier).addCredits(50);
        debugPrint('Perfect day bonus awarded! +50 N-Credits');
      }
    } catch (e) {
      debugPrint('Error checking perfect day: $e');
    }
  }

  // Complete a task
  Future<void> completeTask(String taskId, int baseXp) async {
    try {
      state = state.copyWith(state: TaskState.completing);

      await _firestoreService.markTaskCompleted(taskId, baseXp);

      final user = _ref.read(currentUserProvider);
      final habitState = _ref.read(habitViewModelProvider);

      final task = state.todayTasks.firstWhere((t) => t.id == taskId);
      final habit = habitState.habits.firstWhere(
        (h) => h.id == task.habitId,
        orElse: () => HabitModel(
          id: '',
          userId: '',
          title: '',
          selectedDays: [],
          reminderTime: const TimeOfDay(hour: 0, minute: 0),
          createdAt: DateTime.now(),
        ),
      );

      double xpMultiplier = 1.0;
      double creditMultiplier = 1.0;

      if (user != null) {
        final isMentalHabit =
            habit.title.toLowerCase().contains('read') ||
            habit.title.toLowerCase().contains('study') ||
            habit.title.toLowerCase().contains('learn') ||
            habit.title.toLowerCase().contains('meditate') ||
            habit.title.toLowerCase().contains('journal');

        final isStudyHabit =
            habit.title.toLowerCase().contains('read') ||
            habit.title.toLowerCase().contains('study') ||
            habit.title.toLowerCase().contains('learn');

        // 1. Kiroshi Focus Array (+10% XP on study habits)
        if (user.activeAugments.contains('kiroshi') && isStudyHabit) {
          xpMultiplier += 0.1;
        }

        // 2. Memory Matrix Node (+15% XP on mental habits)
        if (user.unlockedNodes.contains('C2') && isMentalHabit) {
          xpMultiplier += 0.15;
        }

        // 3. Charisma Array Node (Double XP on weekends)
        if (user.unlockedNodes.contains('S2')) {
          final day = DateTime.now().weekday;
          if (day == DateTime.sunday || day == DateTime.saturday) {
            xpMultiplier += 1.0;
          }
        }

        // 4. Adrenaline Booster (2x N-Credits)
        if (user.activeAugments.contains('adrenaline')) {
          creditMultiplier += 1.0;
        }
      }

      final finalXp = (baseXp * xpMultiplier).round();
      final finalCredits = (10 * creditMultiplier).round();

      // Award XP to the user
      _ref.read(authViewModelProvider.notifier).addXp(finalXp);

      // Award N-Credits
      _ref.read(authViewModelProvider.notifier).addCredits(finalCredits);

      // Update weekly challenge progress
      _updateWeeklyChallengeProgress();

      state = state.copyWith(state: TaskState.loaded);
    } catch (e) {
      state = state.copyWith(
        state: TaskState.error,
        errorMessage: 'Failed to complete task: $e',
      );
    }
  }

  // Update weekly challenge progress
  void _updateWeeklyChallengeProgress() {
    try {
      final challengeNotifier =
          _ref.read(weeklyChallengeViewModelProvider.notifier);
      final challengeState = _ref.read(weeklyChallengeViewModelProvider);
      final habitState = _ref.read(habitViewModelProvider);

      for (final challenge in challengeState.challenges) {
        if (challenge.completed ||
            challengeState.completedChallenges.contains(challenge.id)) {
          continue;
        }

        int newProgress = challenge.currentProgress;

        if (challenge.type == 'tasks_completed') {
          newProgress = state.todayTasks.where((t) => t.completed).length;
        } else if (challenge.type == 'habits_completed') {
          newProgress = habitState.habits
              .where((h) => h.isCompletedToday)
              .length;
        } else if (challenge.type == 'streak_days') {
          newProgress =
              habitState.habits.where((h) => h.streak > 0).length;
        }

        challengeNotifier.updateChallengeProgress(
          challenge.id,
          newProgress,
        );

        // Check if challenge is now complete and award credits
        if (newProgress >= challenge.requiredCount &&
            !challengeState.completedChallenges.contains(challenge.id)) {
          challengeNotifier.completeChallenge(challenge.id);
        }
      }
    } catch (e) {
      debugPrint('Error updating weekly challenge progress: $e');
    }
  }

  // Uncomplete a task
  Future<void> uncompleteTask(String taskId) async {
    try {
      state = state.copyWith(state: TaskState.updating);

      final task = state.todayTasks.firstWhere((t) => t.id == taskId);
      final updatedTask = task.markIncomplete();

      await _firestoreService.updateTask(updatedTask);

      state = state.copyWith(state: TaskState.loaded);
    } catch (e) {
      state = state.copyWith(
        state: TaskState.error,
        errorMessage: 'Failed to uncomplete task: $e',
      );
    }
  }

  // Add notes to a task
  Future<void> addTaskNotes(String taskId, String notes) async {
    try {
      state = state.copyWith(state: TaskState.updating);

      final task = state.todayTasks.firstWhere((t) => t.id == taskId);
      final updatedTask = task.addNotes(notes);

      await _firestoreService.updateTask(updatedTask);

      state = state.copyWith(state: TaskState.loaded);
    } catch (e) {
      state = state.copyWith(
        state: TaskState.error,
        errorMessage: 'Failed to add notes: $e',
      );
    }
  }

  // Generate daily tasks for all habits
  Future<void> generateDailyTasks() async {
    try {
      state = state.copyWith(state: TaskState.loading);

      await _firestoreService.generateDailyTasks();

      state = state.copyWith(state: TaskState.loaded);
    } catch (e) {
      state = state.copyWith(
        state: TaskState.error,
        errorMessage: 'Failed to generate daily tasks: $e',
      );
    }
  }

  // Get tasks for a specific date
  Stream<List<TaskModel>> getTasksForDate(DateTime date) {
    return _firestoreService.getTasksForDate(date);
  }

  // Get completed tasks for today
  List<TaskModel> get completedTodayTasks {
    return state.todayTasks.where((task) => task.completed).toList();
  }

  // Get pending tasks for today
  List<TaskModel> get pendingTodayTasks {
    return state.todayTasks.where((task) => !task.completed).toList();
  }

  // Get overdue tasks
  List<TaskModel> get overdueTasks {
    return state.todayTasks.where((task) => task.isOverdue()).toList();
  }

  // Get completion rate for today
  double get todayCompletionRate {
    if (state.todayTasks.isEmpty) return 0.0;
    return completedTodayTasks.length / state.todayTasks.length;
  }

  // Get total XP earned today
  int get todayXPEarned {
    return completedTodayTasks.fold(0, (sum, task) => sum + task.xpEarned);
  }

  // Get tasks by status
  Map<String, List<TaskModel>> getTasksByStatus() {
    return {
      'completed': completedTodayTasks,
      'pending': pendingTodayTasks,
      'overdue': overdueTasks,
    };
  }

  // Get completion statistics for the week
  Map<String, dynamic> getWeeklyStats() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));

    final weekTasks = state.allTasks.where((task) {
      return task.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          task.date.isBefore(weekEnd.add(const Duration(days: 1)));
    }).toList();

    final completedWeekTasks = weekTasks
        .where((task) => task.completed)
        .toList();

    return {
      'totalTasks': weekTasks.length,
      'completedTasks': completedWeekTasks.length,
      'completionRate': weekTasks.isNotEmpty
          ? completedWeekTasks.length / weekTasks.length
          : 0.0,
      'totalXP': completedWeekTasks.fold(0, (sum, task) => sum + task.xpEarned),
    };
  }

  // Get completion statistics for the month
  Map<String, dynamic> getMonthlyStats() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 0);

    final monthTasks = state.allTasks.where((task) {
      return task.date.isAfter(monthStart.subtract(const Duration(days: 1))) &&
          task.date.isBefore(monthEnd.add(const Duration(days: 1)));
    }).toList();

    final completedMonthTasks = monthTasks
        .where((task) => task.completed)
        .toList();

    return {
      'totalTasks': monthTasks.length,
      'completedTasks': completedMonthTasks.length,
      'completionRate': monthTasks.isNotEmpty
          ? completedMonthTasks.length / monthTasks.length
          : 0.0,
      'totalXP': completedMonthTasks.fold(
        0,
        (sum, task) => sum + task.xpEarned,
      ),
    };
  }

  // Get daily completion data for the last 7 days
  List<Map<String, dynamic>> getLast7DaysData() {
    final data = <Map<String, dynamic>>[];
    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayTasks = state.allTasks
          .where((task) => date_utils.DateUtils.isSameDay(task.date, date))
          .toList();
      final completedTasks = dayTasks.where((task) => task.completed).toList();

      data.add({
        'date': date,
        'totalTasks': dayTasks.length,
        'completedTasks': completedTasks.length,
        'completionRate': dayTasks.isNotEmpty
            ? completedTasks.length / dayTasks.length
            : 0.0,
        'xp': completedTasks.fold(0, (sum, task) => sum + task.xpEarned),
      });
    }

    return data;
  }

  // Get task by ID
  TaskModel? getTaskById(String taskId) {
    try {
      return state.todayTasks.firstWhere((task) => task.id == taskId);
    } catch (e) {
      return null;
    }
  }

  // Search tasks
  List<TaskModel> searchTasks(String query) {
    if (query.isEmpty) return state.todayTasks;

    return state.todayTasks.where((task) {
      return task.habitId.toLowerCase().contains(query.toLowerCase()) ||
          (task.notes?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }

  // Clear error state
  void clearError() {
    state = state.copyWith(state: TaskState.loaded, errorMessage: null);
  }

  // Refresh tasks
  Future<void> refresh() async {
    await _loadTasks();
  }

  // Get loading state
  bool get isLoading =>
      state.state == TaskState.loading ||
      state.state == TaskState.completing ||
      state.state == TaskState.updating ||
      state.state == TaskState.deleting;

  // Get error message
  String? get errorMessage => state.errorMessage;

  // Get today's tasks
  List<TaskModel> get todayTasks => state.todayTasks;

  // Get all tasks
  List<TaskModel> get allTasks => state.allTasks;
}

// Stream provider for today's tasks
final todayTasksStreamProvider = StreamProvider<List<TaskModel>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getTodayTasks();
});

// Provider for task statistics
final taskStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final taskState = ref.watch(taskViewModelProvider);
  return {
    'todayTotal': taskState.todayTasks.length,
    'todayCompleted': taskState.completedTodayTasks.length,
    'todayPending': taskState.pendingTodayTasks.length,
    'todayOverdue': taskState.overdueTasks.length,
    'todayCompletionRate': taskState.todayCompletionRate,
    'todayXP': taskState.todayXPEarned,
    'weeklyStats': taskState.getWeeklyStats(),
    'monthlyStats': taskState.getMonthlyStats(),
    'last7Days': taskState.getLast7DaysData(),
  };
});

// Provider for pending tasks count
final pendingTasksCountProvider = Provider<int>((ref) {
  final taskState = ref.watch(taskViewModelProvider);
  return taskState.pendingTodayTasks.length;
});

// Provider for completion progress
final completionProgressProvider = Provider<double>((ref) {
  final taskState = ref.watch(taskViewModelProvider);
  return taskState.todayCompletionRate;
});
