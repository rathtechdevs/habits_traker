import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/habit_model.dart';
import '../models/task_model.dart';
import '../models/analytics_model.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart' as date_utils;

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;

  /// HABIT OPERATIONS ///

  /// Create a new habit
  Future<String> createHabit(HabitModel habit) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      final docRef = await _firestore
          .collection(AppConstants.habitsCollection)
          .add(habit.toFirestore());

      // Update user's total habits count
      await _updateUserHabitsCount();

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create habit: $e');
    }
  }

  /// Get all habits for current user
  Stream<List<HabitModel>> getUserHabits() {
    if (!isAuthenticated) return Stream.value([]);

    return _firestore
        .collection(AppConstants.habitsCollection)
        .where('userId', isEqualTo: currentUserId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => HabitModel.fromFirestore(doc))
            .toList());
  }

  /// Get habit by ID
  Future<HabitModel> getHabitById(String habitId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.habitsCollection)
          .doc(habitId)
          .get();

      if (!doc.exists) {
        throw Exception('Habit not found');
      }

      return HabitModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get habit: $e');
    }
  }

  /// Update habit
  Future<void> updateHabit(HabitModel habit) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      await _firestore
          .collection(AppConstants.habitsCollection)
          .doc(habit.id)
          .update(habit.toFirestore());
    } catch (e) {
      throw Exception('Failed to update habit: $e');
    }
  }

  /// Delete habit
  Future<void> deleteHabit(String habitId) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      await _firestore
          .collection(AppConstants.habitsCollection)
          .doc(habitId)
          .update({'isActive': false});

      // Delete associated tasks
      await _firestore
          .collection(AppConstants.tasksCollection)
          .where('habitId', isEqualTo: habitId)
          .get()
          .then((snapshot) {
        for (var doc in snapshot.docs) {
          doc.reference.delete();
        }
      });

      // Update user's total habits count
      await _updateUserHabitsCount();
    } catch (e) {
      throw Exception('Failed to delete habit: $e');
    }
  }

  /// TASK OPERATIONS ///

  /// Create a new task
  Future<String> createTask(TaskModel task) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      final docRef = await _firestore
          .collection(AppConstants.tasksCollection)
          .add(task.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  /// Get tasks for a specific date
  Stream<List<TaskModel>> getTasksForDate(DateTime date) {
    if (!isAuthenticated) return Stream.value([]);

    final startOfDay = date_utils.DateUtils.startOfDay(date);
    final endOfDay = date_utils.DateUtils.endOfDay(date);

    return _firestore
        .collection(AppConstants.tasksCollection)
        .where('userId', isEqualTo: currentUserId)
        .where('date', isGreaterThanOrEqualTo: startOfDay)
        .where('date', isLessThanOrEqualTo: endOfDay)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TaskModel.fromFirestore(doc))
            .toList());
  }

  /// Get tasks for a date range
  Stream<List<TaskModel>> getTasksForDateRange(DateTime startDate, DateTime endDate) {
    if (!isAuthenticated) return Stream.value([]);

    return _firestore
        .collection(AppConstants.tasksCollection)
        .where('userId', isEqualTo: currentUserId)
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TaskModel.fromFirestore(doc))
            .toList());
  }

  /// Get today's tasks
  Stream<List<TaskModel>> getTodayTasks() {
    return getTasksForDate(DateTime.now());
  }

  /// Update task
  Future<void> updateTask(TaskModel task) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      await _firestore
          .collection(AppConstants.tasksCollection)
          .doc(task.id)
          .update(task.toFirestore());
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  /// Mark task as completed
  Future<void> markTaskCompleted(String taskId, int xp) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      final taskRef = _firestore
          .collection(AppConstants.tasksCollection)
          .doc(taskId);

      await taskRef.update({
        'completed': true,
        'completedAt': DateTime.now(),
        'updatedAt': DateTime.now(),
        'xpEarned': xp,
      });

      // Update user's XP
      await _addUserXp(xp);

      // Update analytics
      await _updateTaskCompletionAnalytics();
    } catch (e) {
      throw Exception('Failed to mark task as completed: $e');
    }
  }

  /// Generate daily tasks for all active habits
  Future<void> generateDailyTasks() async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      final today = DateTime.now();
      final startOfDay = date_utils.DateUtils.startOfDay(today);

      // Get all active habits
      final habitsSnapshot = await _firestore
          .collection(AppConstants.habitsCollection)
          .where('userId', isEqualTo: currentUserId)
          .where('isActive', isEqualTo: true)
          .get();

      // Check if tasks already exist for today
      final existingTasksSnapshot = await _firestore
          .collection(AppConstants.tasksCollection)
          .where('userId', isEqualTo: currentUserId)
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThanOrEqualTo: date_utils.DateUtils.endOfDay(today))
          .get();

      final existingHabitIds = existingTasksSnapshot.docs
          .map((doc) => TaskModel.fromFirestore(doc).habitId)
          .toSet();

      // Create tasks for habits that don't have tasks today
      for (var habitDoc in habitsSnapshot.docs) {
        final habit = HabitModel.fromFirestore(habitDoc);
        
        if (!existingHabitIds.contains(habit.id) && habit.isScheduledForToday()) {
          final task = TaskModel(
            id: '', // Will be generated by Firestore
            habitId: habit.id,
            userId: currentUserId!,
            date: startOfDay,
            createdAt: DateTime.now(),
          );

          await createTask(task);
        }
      }
    } catch (e) {
      throw Exception('Failed to generate daily tasks: $e');
    }
  }

  /// ANALYTICS OPERATIONS ///

  /// Get user analytics
  Stream<AnalyticsModel> getUserAnalytics() {
    if (!isAuthenticated) return Stream.empty();

    return _firestore
        .collection(AppConstants.analyticsCollection)
        .doc(currentUserId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return AnalyticsModel.fromFirestore(doc);
      } else {
        // Create default analytics document
        final defaultAnalytics = AnalyticsModel(
          id: currentUserId!,
          userId: currentUserId!,
          lastUpdated: DateTime.now(),
          createdAt: DateTime.now(),
        );
        _createDefaultAnalytics(defaultAnalytics);
        return defaultAnalytics;
      }
    });
  }

  /// Update analytics
  Future<void> updateAnalytics(AnalyticsModel analytics) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      await _firestore
          .collection(AppConstants.analyticsCollection)
          .doc(currentUserId)
          .set(analytics.toFirestore());
    } catch (e) {
      throw Exception('Failed to update analytics: $e');
    }
  }

  /// USER OPERATIONS ///

  /// Update user XP
  Future<void> _addUserXp(int xp) async {
    try {
      final userRef = _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUserId);

      final userDoc = await userRef.get();
      if (userDoc.exists) {
        final user = UserModel.fromFirestore(userDoc);
        final updatedUser = user.addXp(xp);
        await userRef.update(updatedUser.toFirestore());
      }
    } catch (e) {
      // Log error but don't throw to avoid breaking task completion
      print('Failed to update user XP: $e');
    }
  }

  /// Update user habits count
  Future<void> _updateUserHabitsCount() async {
    try {
      final habitsSnapshot = await _firestore
          .collection(AppConstants.habitsCollection)
          .where('userId', isEqualTo: currentUserId)
          .where('isActive', isEqualTo: true)
          .get();

      final activeHabitsCount = habitsSnapshot.docs.length;

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUserId)
          .update({
        'totalHabits': activeHabitsCount,
        'lastActiveAt': DateTime.now(),
      });
    } catch (e) {
      // Log error but don't throw
      print('Failed to update habits count: $e');
    }
  }

  /// Update task completion analytics
  Future<void> _updateTaskCompletionAnalytics() async {
    try {
      final analyticsRef = _firestore
          .collection(AppConstants.analyticsCollection)
          .doc(currentUserId);

      final analyticsDoc = await analyticsRef.get();
      if (analyticsDoc.exists) {
        final analytics = AnalyticsModel.fromFirestore(analyticsDoc);
        
        // Update today's completion count
        final today = date_utils.DateUtils.formatDate(DateTime.now());
        final updatedAnalytics = analytics.updateWeeklyCompletion(
          DateTime.now(),
          (analytics.weeklyCompletion[today] ?? 0) + 1,
        ).updateMonthlyCompletion(
          DateTime.now(),
          (analytics.monthlyCompletion[today] ?? 0) + 1,
        );

        await analyticsRef.set(updatedAnalytics.toFirestore());
      }
    } catch (e) {
      // Log error but don't throw
      print('Failed to update analytics: $e');
    }
  }

  /// Create default analytics document
  Future<void> _createDefaultAnalytics(AnalyticsModel analytics) async {
    try {
      await _firestore
          .collection(AppConstants.analyticsCollection)
          .doc(currentUserId)
          .set(analytics.toFirestore());
    } catch (e) {
      print('Failed to create default analytics: $e');
    }
  }

  /// Get completion statistics
  Future<Map<String, dynamic>> getCompletionStats() async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      
      final tasksSnapshot = await _firestore
          .collection(AppConstants.tasksCollection)
          .where('userId', isEqualTo: currentUserId)
          .where('date', isGreaterThanOrEqualTo: thirtyDaysAgo)
          .get();

      final tasks = tasksSnapshot.docs
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();

      final totalTasks = tasks.length;
      final completedTasks = tasks.where((task) => task.completed).length;
      final completionRate = totalTasks > 0 ? completedTasks / totalTasks : 0.0;

      return {
        'totalTasks': totalTasks,
        'completedTasks': completedTasks,
        'completionRate': completionRate,
      };
    } catch (e) {
      throw Exception('Failed to get completion stats: $e');
    }
  }

  /// Get habit performance data
  Future<Map<String, dynamic>> getHabitPerformance(String habitId) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');

      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      
      final tasksSnapshot = await _firestore
          .collection(AppConstants.tasksCollection)
          .where('userId', isEqualTo: currentUserId)
          .where('habitId', isEqualTo: habitId)
          .where('date', isGreaterThanOrEqualTo: thirtyDaysAgo)
          .get();

      final tasks = tasksSnapshot.docs
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();

      final totalTasks = tasks.length;
      final completedTasks = tasks.where((task) => task.completed).length;
      final completionRate = totalTasks > 0 ? completedTasks / totalTasks : 0.0;
      final totalXp = tasks.fold(0, (sum, task) => sum + task.xpEarned);

      return {
        'totalTasks': totalTasks,
        'completedTasks': completedTasks,
        'completionRate': completionRate,
        'totalXp': totalXp,
      };
    } catch (e) {
      throw Exception('Failed to get habit performance: $e');
    }
  }
}
