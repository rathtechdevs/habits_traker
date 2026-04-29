import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'habit_provider.dart';

// Mock task data provider for web version
class Task {
  final String id;
  final String habitId;
  final String title;
  final bool completed;
  final int xpValue;
  final DateTime dueDate;
  final String? notes;

  Task({
    required this.id,
    required this.habitId,
    required this.title,
    this.completed = false,
    this.xpValue = 10,
    required this.dueDate,
    this.notes,
  });

  Task copyWith({
    String? id,
    String? habitId,
    String? title,
    bool? completed,
    int? xpValue,
    DateTime? dueDate,
    String? notes,
  }) {
    return Task(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      xpValue: xpValue ?? this.xpValue,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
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
  TaskNotifier() : super(TaskState(tasks: _mockTasks, totalXP: 450));

  static final List<Task> _mockTasks = [
    Task(
      id: '1',
      habitId: '1',
      title: 'Morning Meditation',
      completed: true,
      xpValue: 15,
      dueDate: DateTime.now(),
    ),
    Task(
      id: '2',
      habitId: '2',
      title: 'Exercise',
      completed: true,
      xpValue: 20,
      dueDate: DateTime.now(),
    ),
    Task(
      id: '3',
      habitId: '3',
      title: 'Read Books',
      completed: false,
      xpValue: 10,
      dueDate: DateTime.now(),
    ),
    Task(
      id: '4',
      habitId: '4',
      title: 'Drink Water',
      completed: true,
      xpValue: 5,
      dueDate: DateTime.now(),
    ),
  ];

  void toggleTaskCompletion(String taskId) {
    state = state.copyWith(
      tasks: state.tasks.map((task) {
        if (task.id == taskId) {
          final wasCompleted = task.completed;
          final updatedTask = task.copyWith(completed: !task.completed);
          
          // Update total XP
          final xpChange = wasCompleted ? -task.xpValue : task.xpValue;
          state = state.copyWith(totalXP: state.totalXP + xpChange);
          
          return updatedTask;
        }
        return task;
      }).toList(),
    );
  }

  void addTask(Task task) {
    state = state.copyWith(
      tasks: [...state.tasks, task],
    );
  }

  void updateTask(String taskId, Task updatedTask) {
    state = state.copyWith(
      tasks: state.tasks.map((task) {
        if (task.id == taskId) {
          return updatedTask;
        }
        return task;
      }).toList(),
    );
  }

  void deleteTask(String taskId) {
    final taskToDelete = state.tasks.firstWhere((task) => task.id == taskId);
    state = state.copyWith(
      tasks: state.tasks.where((task) => task.id != taskId).toList(),
      totalXP: taskToDelete.completed ? state.totalXP - taskToDelete.xpValue : state.totalXP,
    );
  }

  void addTaskNote(String taskId, String note) {
    state = state.copyWith(
      tasks: state.tasks.map((task) {
        if (task.id == taskId) {
          return task.copyWith(notes: note);
        }
        return task;
      }).toList(),
    );
  }

  void resetTasks() {
    state = state.copyWith(tasks: _mockTasks, totalXP: 450);
  }

  void generateDailyTasks() {
    // Generate tasks based on habits
    final now = DateTime.now();
    final newTasks = <Task>[];
    
    // This would normally generate from actual habits
    // For demo, we'll create some sample tasks
    newTasks.addAll([
      Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        habitId: '1',
        title: 'Morning Meditation',
        xpValue: 15,
        dueDate: now,
      ),
      Task(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        habitId: '2',
        title: 'Exercise',
        xpValue: 20,
        dueDate: now,
      ),
      Task(
        id: (DateTime.now().millisecondsSinceEpoch + 2).toString(),
        habitId: '3',
        title: 'Read Books',
        xpValue: 10,
        dueDate: now,
      ),
    ]);
    
    state = state.copyWith(tasks: newTasks);
  }
}

final taskProvider = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier();
});
