import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../viewmodels/task_viewmodel.dart';
import '../../../models/task_model.dart';
import '../../../models/habit_model.dart';
import '../../habits/viewmodels/habit_viewmodel.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../widgets/neon_button.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.longAnimation,
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(taskViewModelProvider);
    final taskStats = ref.watch(taskStatsProvider);
    final todayTasks = taskState.todayTasks;

    // Listen for errors
    ref.listen<TaskViewModelState>(taskViewModelProvider, (previous, next) {
      if (next.state == TaskState.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        ref.read(taskViewModelProvider.notifier).clearError();
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.backgroundGradient,
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => ref.read(taskViewModelProvider.notifier).refresh(),
            color: AppTheme.primaryColor,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Stats
                  _buildHeader(taskStats),
                  const SizedBox(height: 24),
                  
                  // Progress Bar
                  _buildProgressBar(taskStats['todayCompletionRate']),
                  const SizedBox(height: 24),
                  
                  // Tasks List
                  Expanded(
                    child: taskState.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryColor,
                            ),
                          )
                        : todayTasks.isEmpty
                            ? _buildEmptyState()
                            : _buildTasksList(todayTasks),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.read(taskViewModelProvider.notifier).generateDailyTasks(),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(
          Icons.refresh,
          color: AppTheme.backgroundColor,
        ),
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today\'s Tasks',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.bold,
          ),
        ).animate(controller: _animationController).fadeIn(),
        const SizedBox(height: 8),
        Text(
          'Complete your daily tasks and earn XP',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.secondaryTextColor,
          ),
        ).animate(controller: _animationController).fadeIn(
          delay: const Duration(milliseconds: 200),
        ),
        const SizedBox(height: 16),
        
        // Stats Cards
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Completed',
                '${stats['todayCompleted']}',
                Icons.check_circle,
                AppTheme.successColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Pending',
                '${stats['todayPending']}',
                Icons.pending,
                AppTheme.warningColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'XP Earned',
                '${stats['todayXP']}',
                Icons.star,
                AppTheme.accentColor,
              ),
            ),
          ],
        ).animate(controller: _animationController).slideY(
          duration: AppConstants.mediumAnimation,
          delay: const Duration(milliseconds: 400),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(double completionRate) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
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
                'Daily Progress',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${(completionRate * 100).toInt()}%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: completionRate,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppTheme.primaryGradient,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate(controller: _animationController).fadeIn(
      delay: const Duration(milliseconds: 600),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 100,
            color: AppTheme.primaryColor.withOpacity(0.5),
          ).animate(controller: _animationController).scale(
            duration: AppConstants.mediumAnimation,
            curve: Curves.elasticOut,
          ),
          const SizedBox(height: 24),
          Text(
            'No tasks for today',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ).animate(controller: _animationController).fadeIn(
            delay: const Duration(milliseconds: 200),
          ),
          const SizedBox(height: 8),
          Text(
            'Enjoy your free time or create new habits',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
            textAlign: TextAlign.center,
          ).animate(controller: _animationController).fadeIn(
            delay: const Duration(milliseconds: 400),
          ),
          const SizedBox(height: 32),
          NeonButton(
            text: 'Generate Tasks',
            onPressed: () => ref.read(taskViewModelProvider.notifier).generateDailyTasks(),
            icon: Icons.refresh,
          ).animate(controller: _animationController).fadeIn(
            delay: const Duration(milliseconds: 600),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList(List<TaskModel> tasks) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return _buildTaskCard(task, index);
      },
    );
  }

  Widget _buildTaskCard(TaskModel task, int index) {
    final habits = ref.watch(habitViewModelProvider).habits;
    final habit = habits.firstWhere(
      (h) => h.id == task.habitId,
      orElse: () => HabitModel(
        id: '',
        userId: '',
        title: 'Task for habit',
        selectedDays: [],
        reminderTime: const TimeOfDay(hour: 0, minute: 0),
        createdAt: DateTime.now(),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: task.completed 
              ? AppTheme.successColor.withOpacity(0.3)
              : habit.color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: GestureDetector(
          onTap: () => _toggleTaskCompletion(task, habit),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: task.completed 
                  ? AppTheme.successColor 
                  : Colors.transparent,
              border: Border.all(
                color: task.completed 
                    ? AppTheme.successColor 
                    : habit.color.withOpacity(0.5),
                width: 2,
              ),
            ),
            child: task.completed
                ? const Icon(
                    Icons.check,
                    color: AppTheme.backgroundColor,
                    size: 16,
                  )
                : null,
          ),
        ),
        title: Row(
          children: [
            Text(
              '${habit.icon ?? '🎯'} ',
              style: const TextStyle(fontSize: 18),
            ),
            Expanded(
              child: Text(
                habit.title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: task.completed 
                      ? AppTheme.secondaryTextColor 
                      : AppTheme.primaryTextColor,
                  decoration: task.completed 
                      ? TextDecoration.lineThrough 
                      : null,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              task.statusText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: task.completed 
                    ? AppTheme.successColor 
                    : _getStatusColor(task.statusColor),
              ),
            ),
            if (task.xpEarned > 0) ...[
              const SizedBox(height: 4),
              Text(
                '+${task.xpEarned} XP',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.accentColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        trailing: task.completed
            ? const Icon(
                Icons.check_circle,
                color: AppTheme.successColor,
              )
            : Icon(
                Icons.circle_outlined,
                color: habit.color.withOpacity(0.5),
              ),
      ),
    ).animate(controller: _animationController).slideX(
      duration: AppConstants.mediumAnimation,
      delay: Duration(milliseconds: 100 * index),
      begin: 0.2,
      end: 0,
    );
  }

  Color _getStatusColor(String statusColor) {
    switch (statusColor) {
      case 'error':
        return AppTheme.errorColor;
      case 'warning':
        return AppTheme.warningColor;
      case 'info':
        return AppTheme.primaryColor;
      default:
        return AppTheme.secondaryTextColor;
    }
  }

  void _toggleTaskCompletion(TaskModel task, HabitModel habit) async {
    if (task.completed) {
      await ref.read(taskViewModelProvider.notifier).uncompleteTask(task.id);
    } else {
      final xp = habit.id.isNotEmpty ? habit.difficulty.xpValue : 10;
      await ref.read(taskViewModelProvider.notifier).completeTask(task.id, xp);
    }
  }
}
