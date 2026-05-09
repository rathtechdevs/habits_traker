import 'dart:async';
import 'mock_html.dart' if (dart.library.html) 'dart:html' as html;
import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../models/analytics_model.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal() {
    _initMockData();
  }

  String? get currentUserId => 'web-user-id';

  final List<HabitModel> _habits = [];
  final List<TaskModel> _tasks = [];
  AnalyticsModel? _analytics;

  final StreamController<List<HabitModel>> _habitsController = StreamController<List<HabitModel>>.broadcast();
  final StreamController<List<TaskModel>> _tasksController = StreamController<List<TaskModel>>.broadcast();
  final StreamController<AnalyticsModel> _analyticsController = StreamController<AnalyticsModel>.broadcast();

  void _initMockData() {
    _habits.addAll([
      HabitModel(
        id: '1',
        title: 'Morning Meditation',
        icon: '🧘',
        streak: 7,
        color: const Color(0xFF00FFFF),
        selectedDays: [1, 2, 3, 4, 5, 6, 7],
        reminderTime: const TimeOfDay(hour: 7, minute: 0),
        difficulty: HabitDifficulty.easy,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        userId: 'web-user-id',
      ),
      HabitModel(
        id: '2',
        title: 'Exercise',
        icon: '💪',
        streak: 5,
        color: const Color(0xFFFF00FF),
        selectedDays: [1, 2, 3, 4, 5],
        reminderTime: const TimeOfDay(hour: 18, minute: 0),
        difficulty: HabitDifficulty.hard,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        userId: 'web-user-id',
      ),
      HabitModel(
        id: '3',
        title: 'Read Books',
        icon: '📚',
        streak: 12,
        color: const Color(0xFF00FF00),
        selectedDays: [2, 4, 6],
        reminderTime: const TimeOfDay(hour: 21, minute: 30),
        difficulty: HabitDifficulty.medium,
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
        userId: 'web-user-id',
      ),
    ]);

    _analytics = AnalyticsModel(
      id: 'mock-id',
      userId: 'web-user-id',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      lastUpdated: DateTime.now(),
      currentStreak: 5,
      bestStreak: 12,
      totalHabits: 3,
      activeHabits: 3,
      totalTasksCompleted: 24,
      totalXpEarned: 480,
    );
    
    _generateMockTasks();
  }

  void _generateMockTasks() {
    final now = DateTime.now();
    for (final habit in _habits) {
      if (habit.isScheduledForToday()) {
        _tasks.add(TaskModel(
          id: 'task_${habit.id}',
          habitId: habit.id,
          userId: 'web-user-id',
          date: now,
          completed: false,
          createdAt: now,
          xpEarned: habit.difficulty.xpValue,
        ));
      }
    }
  }

  // Habits
  Future<void> saveHabit(HabitModel habit) async {
    await createHabit(habit);
  }

  Future<void> createHabit(HabitModel habit) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final newId = habit.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : habit.id;
    final newHabit = habit.copyWith(id: newId);
    _habits.removeWhere((h) => h.id == newHabit.id);
    _habits.add(newHabit);
    
    // Auto-generate task for this habit if scheduled for today
    if (newHabit.isScheduledForToday()) {
      final taskId = 'task_${newHabit.id}';
      if (!_tasks.any((t) => t.id == taskId)) {
        _tasks.add(TaskModel(
          id: taskId,
          habitId: newHabit.id,
          userId: 'web-user-id',
          date: DateTime.now(),
          completed: false,
          createdAt: DateTime.now(),
          xpEarned: newHabit.difficulty.xpValue,
        ));
        _tasksController.add(List.from(_tasks));
      }
    }
    
    _habitsController.add(List.from(_habits));
    _updateAnalyticsOnHabitChange();
  }

  Future<void> updateHabit(HabitModel habit) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _habits.removeWhere((h) => h.id == habit.id);
    _habits.add(habit);
    _habitsController.add(List.from(_habits));
    _updateAnalyticsOnHabitChange();
  }

  Stream<List<HabitModel>> getHabits(String userId) async* {
    yield List.from(_habits);
    yield* _habitsController.stream;
  }

  Stream<List<HabitModel>> getUserHabits() async* {
    yield List.from(_habits);
    yield* _habitsController.stream;
  }

  Future<void> deleteHabit(String habitId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _habits.removeWhere((h) => h.id == habitId);
    _tasks.removeWhere((t) => t.habitId == habitId);
    _habitsController.add(List.from(_habits));
    _tasksController.add(List.from(_tasks));
    _updateAnalyticsOnHabitChange();
  }

  // Tasks
  Future<void> saveTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _tasks.removeWhere((t) => t.id == task.id);
    _tasks.add(task);
    _tasksController.add(List.from(_tasks));
  }

  Future<void> updateTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _tasks.removeWhere((t) => t.id == task.id);
    _tasks.add(task);
    _tasksController.add(List.from(_tasks));
    _updateAnalyticsCompletions();
  }

  Future<void> markTaskCompleted(String taskId, int xp) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final updated = _tasks[index].copyWith(completed: true, completedAt: DateTime.now(), xpEarned: xp);
      _tasks[index] = updated;
      _tasksController.add(List.from(_tasks));
      
      // Update habit streak and completions
      final habitIndex = _habits.indexWhere((h) => h.id == updated.habitId);
      if (habitIndex != -1) {
        final habitUpdated = _habits[habitIndex].markCompleted();
        _habits[habitIndex] = habitUpdated;
        _habitsController.add(List.from(_habits));
      }
      
      _updateAnalyticsCompletions();
    }
  }

  Future<void> generateDailyTasks() async {
    await Future.delayed(const Duration(milliseconds: 100));
    final now = DateTime.now();
    bool updated = false;
    for (final habit in _habits) {
      if (habit.isScheduledForToday()) {
        final taskId = 'task_${habit.id}';
        if (!_tasks.any((t) => t.id == taskId)) {
          _tasks.add(TaskModel(
            id: taskId,
            habitId: habit.id,
            userId: 'web-user-id',
            date: now,
            completed: false,
            createdAt: now,
            xpEarned: habit.difficulty.xpValue,
          ));
          updated = true;
        }
      }
    }
    if (updated) {
      _tasksController.add(List.from(_tasks));
    }
  }

  Stream<List<TaskModel>> getTasks(String userId, DateTime date) async* {
    yield List.from(_tasks);
    yield* _tasksController.stream;
  }

  Stream<List<TaskModel>> getTodayTasks() async* {
    yield List.from(_tasks);
    yield* _tasksController.stream;
  }

  Stream<List<TaskModel>> getTasksForDate(DateTime date) async* {
    yield List.from(_tasks);
    yield* _tasksController.stream;
  }

  Stream<List<TaskModel>> getTasksForDateRange(DateTime start, DateTime end) async* {
    yield List.from(_tasks);
    yield* _tasksController.stream;
  }

  // User
  Future<void> saveUser(UserModel user) async {
    await Future.delayed(const Duration(milliseconds: 100));
    // In web mode, persist user data to localStorage
    if (currentUserId == 'web-user-id') {
      _persistUserData(user);
    }
  }

  Future<UserModel?> getUser(String userId) async {
    // In web mode, load user data from localStorage
    if (currentUserId == 'web-user-id') {
      return _loadPersistedUserData();
    }
    return null;
  }

  void _persistUserData(UserModel user) {
    try {
      html.window.localStorage['user_credits'] = user.credits.toString();
      html.window.localStorage['user_level'] = user.level.toString();
      html.window.localStorage['user_xp'] = user.xp.toString();
      html.window.localStorage['user_totalXp'] = user.totalXp.toString();
      html.window.localStorage['user_unlockedNodes'] = user.unlockedNodes.join(',');
      html.window.localStorage['user_activeAugments'] = user.activeAugments.join(',');
    } catch (e) {
      debugPrint('Error persisting user data: $e');
    }
  }

  UserModel? _loadPersistedUserData() {
    try {
      final credits = html.window.localStorage['user_credits'];
      final level = html.window.localStorage['user_level'];
      final xp = html.window.localStorage['user_xp'];
      final totalXp = html.window.localStorage['user_totalXp'];
      final unlockedNodes = html.window.localStorage['user_unlockedNodes'];
      final activeAugments = html.window.localStorage['user_activeAugments'];

      return UserModel.fromMap({
        'id': 'web-user-id',
        'email': html.window.localStorage['auth_email'] ?? 'user@example.com',
        'name': html.window.localStorage['auth_name'] ?? 'User',
        'level': int.tryParse(level ?? '1') ?? 1,
        'xp': int.tryParse(xp ?? '0') ?? 0,
        'totalXp': int.tryParse(totalXp ?? '0') ?? 0,
        'createdAt': DateTime.now().toIso8601String(),
        'lastActiveAt': DateTime.now().toIso8601String(),
        'achievements': [],
        'preferences': {},
        'notificationsEnabled': true,
        'credits': int.tryParse(credits ?? '100') ?? 100,
        'unlockedNodes': unlockedNodes?.split(',') ?? [],
        'activeAugments': activeAugments?.split(',') ?? [],
        'boosterExpiresAt': null,
      });
    } catch (e) {
      debugPrint('Error loading user data: $e');
      return null;
    }
  }

  // Analytics
  Future<void> saveAnalytics(AnalyticsModel analytics) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _analytics = analytics;
    _analyticsController.add(_analytics!);
  }

  Future<void> updateAnalytics(AnalyticsModel analytics) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _analytics = analytics;
    _analyticsController.add(_analytics!);
  }

  Stream<AnalyticsModel> getUserAnalytics() async* {
    if (_analytics != null) {
      yield _analytics!;
    }
    yield* _analyticsController.stream;
  }

  Future<AnalyticsModel?> getAnalytics(String userId) async {
    return _analytics;
  }

  Future<Map<String, dynamic>> getCompletionStats() async {
    return {};
  }

  Future<Map<String, dynamic>> getHabitPerformance(String habitId) async {
    return {};
  }

  void _updateAnalyticsOnHabitChange() {
    if (_analytics != null) {
      _analytics = _analytics!.copyWith(
        totalHabits: _habits.length,
        activeHabits: _habits.where((h) => h.isActive).length,
        lastUpdated: DateTime.now(),
      );
      _analyticsController.add(_analytics!);
    }
  }

  void _updateAnalyticsCompletions() {
    if (_analytics != null) {
      final now = DateTime.now();
      final totalCompleted = _tasks.where((t) => t.completed).length;
      final totalXp = _tasks.where((t) => t.completed).fold(480, (sum, t) => sum + t.xpEarned);

      final Map<String, int> weeklyMap = Map<String, int>.from(_analytics!.weeklyCompletion);
      final Map<String, int> monthlyMap = Map<String, int>.from(_analytics!.monthlyCompletion);

      final Map<String, int> dailyCounts = {};
      for (final task in _tasks) {
        if (task.completed) {
          final dateToUse = task.completedAt ?? task.date;
          final dateKey = _formatDateKey(dateToUse);
          dailyCounts[dateKey] = (dailyCounts[dateKey] ?? 0) + 1;
        } else {
          final dateKey = _formatDateKey(task.date);
          if (!dailyCounts.containsKey(dateKey)) {
            dailyCounts[dateKey] = 0;
          }
        }
      }

      dailyCounts.forEach((dateKey, count) {
        weeklyMap[dateKey] = count;
        monthlyMap[dateKey] = count;
      });

      _analytics = _analytics!.copyWith(
        totalTasksCompleted: totalCompleted + 24,
        totalXpEarned: totalXp,
        weeklyCompletion: weeklyMap,
        monthlyCompletion: monthlyMap,
        lastUpdated: now,
      );
      _analyticsController.add(_analytics!);
    }
  }

  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
