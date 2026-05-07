import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/web_notification_service.dart';

// Firebase task data provider for mobile platforms
class Task {
  final String id;
  final String habitId;
  final String title;
  final bool completed;
  final int xpValue;
  final DateTime dueDate;
  final String? notes;
  final DateTime createdAt;
  final String userId;

  Task({
    required this.id,
    required this.habitId,
    required this.title,
    this.completed = false,
    this.xpValue = 10,
    required this.dueDate,
    this.notes,
    required this.createdAt,
    required this.userId,
  });

  Task copyWith({
    String? id,
    String? habitId,
    String? title,
    bool? completed,
    int? xpValue,
    DateTime? dueDate,
    String? notes,
    DateTime? createdAt,
    String? userId,
  }) {
    return Task(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      xpValue: xpValue ?? this.xpValue,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
    );
  }

  factory Task.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Task(
      id: doc.id,
      habitId: data['habitId'] ?? '',
      title: data['title'] ?? '',
      completed: data['completed'] ?? false,
      xpValue: data['xpValue'] ?? 10,
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      notes: data['notes'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'habitId': habitId,
      'title': title,
      'completed': completed,
      'xpValue': xpValue,
      'dueDate': Timestamp.fromDate(dueDate),
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'userId': userId,
    };
  }
}

class TaskState {
  final List<Task> tasks;
  final bool isLoading;
  final String? error;
  final int totalXP;

  TaskState({
    required this.tasks,
    this.isLoading = false,
    this.error,
    this.totalXP = 0,
  });

  TaskState copyWith({
    List<Task>? tasks,
    bool? isLoading,
    String? error,
    int? totalXP,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      totalXP: totalXP ?? this.totalXP,
    );
  }

  List<Task> get todayTasks => tasks.where((task) {
    final now = DateTime.now();
    return task.dueDate.day == now.day &&
           task.dueDate.month == now.month &&
           task.dueDate.year == now.year;
  }).toList();

  List<Task> get completedTodayTasks => todayTasks.where((task) => task.completed).toList();
  List<Task> get pendingTodayTasks => todayTasks.where((task) => !task.completed).toList();

  double get todayCompletionRate {
    if (todayTasks.isEmpty) return 0.0;
    return completedTodayTasks.length / todayTasks.length;
  }

  int get todayXPEarned => completedTodayTasks.fold(0, (sum, task) => sum + task.xpValue);
}

class TaskNotifier extends StateNotifier<TaskState> {
  TaskNotifier() : super(TaskState(tasks: [], isLoading: false, totalXP: 0));

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _ensureUser() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  Future<void> loadTasks() async {
    try {
      state = state.copyWith(isLoading: true);
      await _ensureUser();
      
      final userId = _auth.currentUser!.uid;
      final snapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .orderBy('dueDate', descending: false)
          .get();
      
      final tasks = snapshot.docs
          .map((doc) => Task.fromFirestore(doc))
          .toList();
      
      final totalXP = tasks.where((task) => task.completed)
          .fold(0, (sum, task) => sum + task.xpValue);
      
      state = state.copyWith(tasks: tasks, isLoading: false, totalXP: totalXP);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    try {
      final task = state.tasks.firstWhere((t) => t.id == taskId);
      final wasCompleted = task.completed;
      final updatedTask = task.copyWith(completed: !task.completed);
      
      await _firestore
          .collection('tasks')
          .doc(taskId)
          .update(updatedTask.toFirestore());
      
      // Update local state and XP
      final xpChange = wasCompleted ? -task.xpValue : task.xpValue;
      state = state.copyWith(
        tasks: state.tasks.map((t) {
          if (t.id == taskId) {
            return updatedTask;
          }
          return t;
        }).toList(),
        totalXP: state.totalXP + xpChange,
      );
      
      // Send notification when task is completed
      if (!wasCompleted) {
        await WebNotificationService().showNotification(
          title: 'Task Completed!',
          body: '${task.title} - +${task.xpValue} XP',
        );
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await _ensureUser();
      
      final newTask = task.copyWith(
        userId: _auth.currentUser!.uid,
        createdAt: DateTime.now(),
      );
      
      final docRef = await _firestore.collection('tasks').add(newTask.toFirestore());
      final createdTask = newTask.copyWith(id: docRef.id);
      
      state = state.copyWith(
        tasks: [...state.tasks, createdTask],
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateTask(String taskId, Task updatedTask) async {
    try {
      await _firestore
          .collection('tasks')
          .doc(taskId)
          .update(updatedTask.toFirestore());
      
      state = state.copyWith(
        tasks: state.tasks.map((task) {
          if (task.id == taskId) {
            return updatedTask;
          }
          return task;
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
      
      final taskToDelete = state.tasks.firstWhere((task) => task.id == taskId);
      state = state.copyWith(
        tasks: state.tasks.where((task) => task.id != taskId).toList(),
        totalXP: taskToDelete.completed ? state.totalXP - taskToDelete.xpValue : state.totalXP,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> addTaskNote(String taskId, String note) async {
    try {
      final task = state.tasks.firstWhere((t) => t.id == taskId);
      final updatedTask = task.copyWith(notes: note);
      
      await updateTask(taskId, updatedTask);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> generateDailyTasks() async {
    try {
      await _ensureUser();
      
      final userId = _auth.currentUser!.uid;
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      
      // Check if tasks already exist for today
      final existingTasks = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .where('dueDate', isGreaterThanOrEqualTo: startOfDay)
          .where('dueDate', isLessThan: endOfDay)
          .get();
      
      if (existingTasks.docs.isEmpty) {
        // Generate sample tasks for demo
        final sampleTasks = [
          Task(
            id: '',
            habitId: '1',
            title: 'Morning Meditation',
            xpValue: 15,
            dueDate: now,
            createdAt: now,
            userId: userId,
          ),
          Task(
            id: '',
            habitId: '2',
            title: 'Exercise',
            xpValue: 20,
            dueDate: now,
            createdAt: now,
            userId: userId,
          ),
          Task(
            id: '',
            habitId: '3',
            title: 'Read Books',
            xpValue: 10,
            dueDate: now,
            createdAt: now,
            userId: userId,
          ),
        ];
        
        for (final task in sampleTasks) {
          await addTask(task);
        }
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final taskProviderMobile = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier();
});
