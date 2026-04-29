import 'package:flutter_riverpod/flutter_riverpod.dart';

// Web-compatible task data provider using mock data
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

  Future<void> loadTasks() async {
    try {
      state = state.copyWith(isLoading: true);
      
      // Simulate loading delay
      await Future.delayed(const Duration(seconds: 1));
      
      final mockTasks = [
        Task(
          id: '1',
          habitId: '1',
          title: 'Morning Meditation',
          completed: true,
          xpValue: 15,
          dueDate: DateTime.now(),
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          userId: 'demo_user',
        ),
        Task(
          id: '2',
          habitId: '2',
          title: 'Exercise',
          completed: true,
          xpValue: 20,
          dueDate: DateTime.now(),
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          userId: 'demo_user',
        ),
        Task(
          id: '3',
          habitId: '3',
          title: 'Read Books',
          completed: false,
          xpValue: 10,
          dueDate: DateTime.now(),
          createdAt: DateTime.now().subtract(const Duration(hours: 6)),
          userId: 'demo_user',
        ),
        Task(
          id: '4',
          habitId: '4',
          title: 'Drink Water',
          completed: true,
          xpValue: 5,
          dueDate: DateTime.now(),
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          userId: 'demo_user',
        ),
      ];
      
      final totalXP = mockTasks.where((task) => task.completed)
          .fold(0, (sum, task) => sum + task.xpValue);
      
      state = state.copyWith(tasks: mockTasks, isLoading: false, totalXP: totalXP);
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
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> addTask(Task task) async {
    try {
      final newTask = task.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        userId: 'demo_user',
      );
      
      state = state.copyWith(
        tasks: [...state.tasks, newTask],
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateTask(String taskId, Task updatedTask) async {
    try {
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
      final now = DateTime.now();
      final sampleTasks = [
        Task(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          habitId: '1',
          title: 'Morning Meditation',
          xpValue: 15,
          dueDate: now,
          createdAt: now,
          userId: 'demo_user',
        ),
        Task(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          habitId: '2',
          title: 'Exercise',
          xpValue: 20,
          dueDate: now,
          createdAt: now,
          userId: 'demo_user',
        ),
        Task(
          id: (DateTime.now().millisecondsSinceEpoch + 2).toString(),
          habitId: '3',
          title: 'Read Books',
          xpValue: 10,
          dueDate: now,
          createdAt: now,
          userId: 'demo_user',
        ),
      ];
      
      for (final task in sampleTasks) {
        await addTask(task);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final taskProviderWeb = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier();
});
