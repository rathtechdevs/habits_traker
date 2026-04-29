import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';

// Complete web-compatible version without Firebase dependencies

// Mock Habit class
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

// Mock Task class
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

// Mock State classes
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

class AIState {
  final String currentSuggestion;
  final bool isLoading;
  final List<AIInsight> insights;

  AIState({
    required this.currentSuggestion,
    this.isLoading = false,
    this.insights = const [],
  });

  AIState copyWith({
    String? currentSuggestion,
    bool? isLoading,
    List<AIInsight>? insights,
  }) {
    return AIState(
      currentSuggestion: currentSuggestion ?? this.currentSuggestion,
      isLoading: isLoading ?? this.isLoading,
      insights: insights ?? this.insights,
    );
  }
}

class AIInsight {
  final String id;
  final String message;
  final String category;
  final DateTime createdAt;
  final bool isRead;

  AIInsight({
    required this.id,
    required this.message,
    required this.category,
    required this.createdAt,
    this.isRead = false,
  });
}

// Mock Providers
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
}

class AINotifier extends StateNotifier<AIState> {
  AINotifier() : super(AIState(currentSuggestion: _getRandomSuggestion()));

  static String _getRandomSuggestion() {
    final suggestions = [
      "The secret of getting ahead is getting started.",
      "Success is the sum of small efforts repeated day in and day out.",
      "Don't watch the clock; do what it does. Keep going.",
      "The only way to do great work is to love what you do.",
      "Believe you can and you're halfway there.",
    ];
    return suggestions[DateTime.now().millisecond % suggestions.length];
  }

  void generateNewSuggestion() {
    state = state.copyWith(isLoading: true);
    
    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      state = state.copyWith(
        currentSuggestion: _getRandomSuggestion(),
        isLoading: false,
      );
    });
  }
}

// Provider instances
final habitProvider = StateNotifierProvider<HabitNotifier, HabitState>((ref) {
  return HabitNotifier();
});

final taskProvider = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier();
});

final aiProvider = StateNotifierProvider<AINotifier, AIState>((ref) {
  return AINotifier();
});

void main() {
  runApp(const ProviderScope(child: NeuroHabitWebApp()));
}

class NeuroHabitWebApp extends StatelessWidget {
  const NeuroHabitWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NeuroHabit - Web Demo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}

// Router configuration
final GoRouter _router = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainNavigationScreen(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/habits',
          builder: (context, state) => const HabitsScreen(),
        ),
        GoRoute(
          path: '/tasks',
          builder: (context, state) => const TasksScreen(),
        ),
        GoRoute(
          path: '/stats',
          builder: (context, state) => const StatsScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
  ],
);

// Main Navigation Screen with Bottom Navigation
class MainNavigationScreen extends StatelessWidget {
  final Widget child;
  
  const MainNavigationScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.backgroundGradient,
          ),
        ),
        child: Column(
          children: [
            Expanded(child: child),
            _buildBottomNavigationBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    final String currentPath = GoRouterState.of(context).uri.toString();
    
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(context, Icons.dashboard_outlined, Icons.dashboard, 'Dashboard', '/dashboard', currentPath),
          _buildNavItem(context, Icons.psychology_outlined, Icons.psychology, 'Habits', '/habits', currentPath),
          _buildNavItem(context, Icons.task_alt_outlined, Icons.task_alt, 'Tasks', '/tasks', currentPath),
          _buildNavItem(context, Icons.analytics_outlined, Icons.analytics, 'Stats', '/stats', currentPath),
          _buildNavItem(context, Icons.person_outlined, Icons.person, 'Profile', '/profile', currentPath),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, IconData activeIcon, String label, String route, String currentPath) {
    final bool isActive = currentPath == route;
    
    return GestureDetector(
      onTap: () => context.go(route),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? AppTheme.primaryColor : AppTheme.secondaryTextColor,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppTheme.primaryColor : AppTheme.secondaryTextColor,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dashboard Screen
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskProvider);
    final habitState = ref.watch(habitProvider);
    final aiState = ref.watch(aiProvider);
    final unreadInsights = aiState.insights.where((insight) => !insight.isRead).toList();
    
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, User! 👋',
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: AppTheme.primaryTextColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ).animate().fadeIn(delay: 200.ms),
                        const SizedBox(height: 8),
                        Text(
                          'Ready to build some amazing habits today?',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.secondaryTextColor,
                          ),
                        ).animate().fadeIn(delay: 400.ms),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Stack(
                      children: [
                        const Icon(
                          Icons.notifications,
                          color: AppTheme.primaryColor,
                          size: 24,
                        ),
                        if (unreadInsights.isNotEmpty)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ).animate().scale(delay: 600.ms),
                ],
              ),
              const SizedBox(height: 24),
              
              // Progress Ring
              _buildProgressRing(context, taskState),
              const SizedBox(height: 24),
              
              // Quick Stats
              _buildQuickStats(context, taskState, habitState),
              const SizedBox(height: 24),
              
              // AI Suggestion
              _buildAISuggestionCard(context, ref, aiState),
              const SizedBox(height: 24),
              
              // Today's Tasks Preview
              _buildTodayTasksPreview(context, taskState),
              const SizedBox(height: 24), // Add some padding at the bottom
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressRing(BuildContext context, TaskState taskState) {
    final completionRate = taskState.todayCompletionRate;
    final completedTasks = taskState.completedTodayTasks.length;
    final totalTasks = taskState.todayTasks.length;
    final xpEarned = taskState.todayXPEarned;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Today\'s Progress',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 20),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 150,
                width: 150,
                child: CircularProgressIndicator(
                  value: completionRate,
                  strokeWidth: 12,
                  backgroundColor: AppTheme.surfaceColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    completionRate >= 0.8 ? AppTheme.successColor :
                    completionRate >= 0.5 ? AppTheme.warningColor :
                    AppTheme.primaryColor,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(completionRate * 100).toInt()}%',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: AppTheme.primaryTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$completedTasks/$totalTasks tasks',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildProgressItem('Completed', '$completedTasks', Icons.check_circle, AppTheme.successColor),
              _buildProgressItem('Pending', '${taskState.pendingTodayTasks.length}', Icons.pending, AppTheme.warningColor),
              _buildProgressItem('XP Earned', '$xpEarned', Icons.star, AppTheme.accentColor),
            ],
          ),
        ],
      ),
    ).animate().scale(delay: 800.ms);
  }

  Widget _buildProgressItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.secondaryTextColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats(BuildContext context, TaskState taskState, HabitState habitState) {
    final currentStreak = habitState.habits.fold(0, (max, habit) => habit.streak > max ? habit.streak : max);
    final activeHabits = habitState.activeHabits.length;
    final completionRate = taskState.todayCompletionRate;
    final totalXP = taskState.totalXP;
    
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Current Streak', '$currentStreak', Icons.local_fire_department, AppTheme.secondaryColor),
        _buildStatCard('Active Habits', '$activeHabits', Icons.psychology, AppTheme.primaryColor),
        _buildStatCard('Completion Rate', '${(completionRate * 100).toInt()}%', Icons.trending_up, AppTheme.successColor),
        _buildStatCard('Total XP', '$totalXP', Icons.star, AppTheme.accentColor),
      ],
    ).animate().fadeIn(delay: 1000.ms);
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.secondaryTextColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAISuggestionCard(BuildContext context, WidgetRef ref, AIState aiState) {
    final unreadInsights = aiState.insights.where((insight) => !insight.isRead).toList();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.secondaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: AppTheme.secondaryColor, size: 24),
              const SizedBox(width: 8),
              Text(
                'AI Insight',
                style: const TextStyle(
                  color: AppTheme.secondaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (aiState.isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: AppTheme.secondaryColor,
                    strokeWidth: 2,
                  ),
                )
              else
                IconButton(
                  onPressed: () {
                    ref.read(aiProvider.notifier).generateNewSuggestion();
                  },
                  icon: const Icon(Icons.refresh, color: AppTheme.secondaryColor),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (aiState.isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: AppTheme.secondaryColor,
              ),
            )
          else
            Text(
              aiState.currentSuggestion,
              style: const TextStyle(
                color: AppTheme.primaryTextColor,
                fontStyle: FontStyle.italic,
                fontSize: 16,
              ),
            ),
        ],
      ),
    ).animate().fadeIn(delay: 1200.ms);
  }

  Widget _buildTodayTasksPreview(BuildContext context, TaskState taskState) {
    final todayTasks = taskState.todayTasks.take(3).toList();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Tasks',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.primaryTextColor,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/tasks'),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (todayTasks.isEmpty)
            Text(
              'No tasks for today. Enjoy your free time!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
            )
          else
            ...todayTasks.map((task) => _buildTaskPreview(context, task)),
        ],
      ),
    ).animate().fadeIn(delay: 1400.ms);
  }

  Widget _buildTaskPreview(BuildContext context, Task task) {
    return Consumer(
      builder: (context, ref, child) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  ref.read(taskProvider.notifier).toggleTaskCompletion(task.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        task.completed 
                            ? 'Task marked as incomplete'
                            : 'Task completed! +${task.xpValue} XP',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.completed ? AppTheme.successColor : Colors.transparent,
                    border: Border.all(
                      color: task.completed ? AppTheme.successColor : AppTheme.primaryColor.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: task.completed
                      ? const Icon(Icons.check, color: AppTheme.backgroundColor, size: 16)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        color: task.completed ? AppTheme.secondaryTextColor : AppTheme.primaryTextColor,
                        decoration: task.completed ? TextDecoration.lineThrough : null,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          task.completed ? 'Completed' : 'Pending',
                          style: TextStyle(
                            color: task.completed ? AppTheme.successColor : AppTheme.warningColor,
                            fontSize: 12,
                          ),
                        ),
                        if (!task.completed) ...[
                          const SizedBox(width: 8),
                          Text(
                            '+${task.xpValue} XP',
                            style: const TextStyle(
                              color: AppTheme.accentColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (task.completed)
                const Icon(Icons.check_circle, color: AppTheme.successColor, size: 20),
            ],
          ),
        );
      },
    );
  }
}

// Habits Screen
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitState = ref.watch(habitProvider);
    
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Habits',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Track your daily habits and build consistency',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 24),
              
              // Habit Cards
              Expanded(
                child: ListView(
                  children: habitState.habits.map((habit) => _buildHabitCard(context, habit)).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateHabitDialog(context, ref),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: AppTheme.backgroundColor),
      ),
    );
  }

  void _showCreateHabitDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final iconController = TextEditingController();
    final difficultyController = TextEditingController(text: 'Medium');
    var selectedDays = <String>[];
    var selectedColor = AppTheme.primaryColor;
    
    final daysOfWeek = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final difficulties = ['Easy', 'Medium', 'Hard'];
    final colors = [AppTheme.primaryColor, AppTheme.secondaryColor, AppTheme.accentColor, AppTheme.successColor, AppTheme.warningColor];
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create New Habit'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Habit Title',
                    hintText: 'e.g., Morning Meditation',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: iconController,
                  decoration: const InputDecoration(
                    labelText: 'Icon (Emoji)',
                    hintText: 'e.g., 🧘',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: difficultyController.text,
                  decoration: const InputDecoration(
                    labelText: 'Difficulty',
                    border: OutlineInputBorder(),
                  ),
                  items: difficulties.map((difficulty) {
                    return DropdownMenuItem(
                      value: difficulty,
                      child: Text(difficulty),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      difficultyController.text = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                const Text('Schedule Days:'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: daysOfWeek.map((day) {
                    final isSelected = selectedDays.contains(day);
                    return FilterChip(
                      label: Text(day),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            selectedDays.add(day);
                          } else {
                            selectedDays.remove(day);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty && 
                    iconController.text.isNotEmpty && 
                    selectedDays.isNotEmpty) {
                  final newHabit = Habit(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text,
                    icon: iconController.text,
                    streak: 0,
                    color: selectedColor,
                    schedule: selectedDays,
                    difficulty: difficultyController.text,
                  );
                  
                  ref.read(habitProvider.notifier).addHabit(newHabit);
                  Navigator.of(context).pop();
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Habit created successfully!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all required fields')),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitCard(BuildContext context, Habit habit) {
    return Consumer(
      builder: (context, ref, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardColor.withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: habit.color.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: habit.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(habit.icon, style: const TextStyle(fontSize: 30)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.title,
                          style: const TextStyle(
                            color: AppTheme.primaryTextColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.local_fire_department, color: habit.color, size: 20),
                            const SizedBox(width: 4),
                            Text(
                              '${habit.streak} days streak',
                              style: TextStyle(
                                color: habit.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: habit.color.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                habit.difficulty,
                                style: TextStyle(
                                  color: habit.color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ref.read(habitProvider.notifier).toggleHabitCompletion(habit.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            habit.isCompleted 
                                ? 'Habit marked as incomplete'
                                : 'Habit completed! Keep it up!',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: habit.isCompleted ? habit.color : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: habit.color,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        habit.isCompleted ? Icons.check : Icons.add,
                        color: habit.isCompleted ? AppTheme.backgroundColor : habit.color,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Schedule: ',
                    style: TextStyle(
                      color: AppTheme.secondaryTextColor,
                    ),
                  ),
                  ...habit.schedule.map((day) => Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: habit.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        day,
                        style: TextStyle(
                          color: habit.color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// Tasks Screen
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskProvider);
    
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Tasks',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppTheme.primaryTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete your daily tasks and earn XP',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 24),
            
            // Progress Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor.withOpacity(0.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildProgressStat('Completed', '${taskState.completedTodayTasks.length}', AppTheme.successColor),
                  _buildProgressStat('Pending', '${taskState.pendingTodayTasks.length}', AppTheme.warningColor),
                  _buildProgressStat('XP Earned', '${taskState.todayXPEarned}', AppTheme.accentColor),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Task Cards
            Expanded(
              child: ListView(
                children: taskState.todayTasks.map((task) => _buildTaskCard(context, task)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.secondaryTextColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard(BuildContext context, Task task) {
    return Consumer(
      builder: (context, ref, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardColor.withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: task.completed 
                  ? AppTheme.successColor.withOpacity(0.3)
                  : AppTheme.primaryColor.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  ref.read(taskProvider.notifier).toggleTaskCompletion(task.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        task.completed 
                            ? 'Task marked as incomplete'
                            : 'Task completed! +${task.xpValue} XP',
                      ),
                      duration: const Duration(seconds: 2),
                      backgroundColor: task.completed ? AppTheme.warningColor : AppTheme.successColor,
                    ),
                  );
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.completed ? AppTheme.successColor : Colors.transparent,
                    border: Border.all(
                      color: task.completed ? AppTheme.successColor : AppTheme.primaryColor.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: task.completed
                      ? const Icon(Icons.check, color: AppTheme.backgroundColor, size: 20)
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        color: task.completed ? AppTheme.secondaryTextColor : AppTheme.primaryTextColor,
                        decoration: task.completed ? TextDecoration.lineThrough : null,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          task.completed ? 'Completed' : 'Pending',
                          style: TextStyle(
                            color: task.completed ? AppTheme.successColor : AppTheme.warningColor,
                            fontSize: 12,
                          ),
                        ),
                        if (!task.completed) ...[
                          const SizedBox(width: 8),
                          Text(
                            '+${task.xpValue} XP',
                            style: const TextStyle(
                              color: AppTheme.accentColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                        if (task.completed) ...[
                          const SizedBox(width: 8),
                          Text(
                            '✓ Earned ${task.xpValue} XP',
                            style: const TextStyle(
                              color: AppTheme.successColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (task.notes != null && task.notes!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.notes!,
                        style: const TextStyle(
                          color: AppTheme.secondaryTextColor,
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (task.completed)
                const Icon(Icons.check_circle, color: AppTheme.successColor),
              if (!task.completed)
                IconButton(
                  onPressed: () {
                    // Add note functionality
                    _showAddNoteDialog(context, ref, task);
                  },
                  icon: const Icon(Icons.note_add, color: AppTheme.primaryColor, size: 20),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showAddNoteDialog(BuildContext context, WidgetRef ref, Task task) {
    final controller = TextEditingController(text: task.notes ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Note'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter a note for this task...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(taskProvider.notifier).addTaskNote(task.id, controller.text);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Note added successfully!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// Stats Screen
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Progress',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Track your progress and achievements',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 24),
              
              // Stats Cards
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _buildStatCard('Current Streak', '7', Icons.local_fire_department, AppTheme.secondaryColor),
                  _buildStatCard('Best Streak', '12', Icons.emoji_events, AppTheme.warningColor),
                  _buildStatCard('Completion Rate', '85%', Icons.trending_up, AppTheme.successColor),
                  _buildStatCard('Total XP', '450', Icons.star, AppTheme.accentColor),
                ],
              ),
              const SizedBox(height: 24),
              
              // Progress Chart Placeholder
              Container(
                height: 200,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Progress',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppTheme.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.analytics, size: 48, color: AppTheme.primaryColor.withOpacity(0.5)),
                            const SizedBox(height: 12),
                            Text(
                              'Charts coming soon!',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.secondaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Achievements
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.warningColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Achievements',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppTheme.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildAchievement('First Habit', Icons.star, true),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildAchievement('Week Warrior', Icons.local_fire_department, true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildAchievement('Monthly Master', Icons.emoji_events, false),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildAchievement('Legendary', Icons.military_tech, false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24), // Add padding at the bottom
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.secondaryTextColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievement(String title, IconData icon, bool unlocked) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked 
            ? AppTheme.successColor.withOpacity(0.1)
            : AppTheme.cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked 
              ? AppTheme.successColor.withOpacity(0.3)
              : AppTheme.disabledTextColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: unlocked 
                ? AppTheme.successColor
                : AppTheme.disabledTextColor,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: unlocked 
                  ? AppTheme.primaryTextColor
                  : AppTheme.disabledTextColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Profile Screen
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppTheme.primaryTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            
            // Profile Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardColor.withOpacity(0.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: AppTheme.primaryColor,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Demo User',
                    style: TextStyle(
                      color: AppTheme.primaryTextColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'demo@neurohabit.app',
                    style: TextStyle(
                      color: AppTheme.secondaryTextColor,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildProfileStat('Level', '12'),
                      _buildProfileStat('XP', '450'),
                      _buildProfileStat('Habits', '5'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Settings Options
            Expanded(
              child: ListView(
                children: [
                  _buildSettingsOption('Notifications', Icons.notifications),
                  _buildSettingsOption('Privacy', Icons.lock),
                  _buildSettingsOption('Help & Support', Icons.help),
                  _buildSettingsOption('About', Icons.info),
                  _buildSettingsOption('Sign Out', Icons.logout, isDestructive: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.primaryColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.secondaryTextColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsOption(String title, IconData icon, {bool isDestructive = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDestructive 
              ? AppTheme.errorColor.withOpacity(0.2)
              : AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDestructive ? AppTheme.errorColor : AppTheme.primaryColor,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isDestructive ? AppTheme.errorColor : AppTheme.primaryTextColor,
                fontSize: 16,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: AppTheme.secondaryTextColor,
            size: 20,
          ),
        ],
      ),
    );
  }
}
