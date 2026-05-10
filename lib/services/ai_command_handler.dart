import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Import necessary viewmodels for execution
import '../features/habits/viewmodels/habit_viewmodel.dart';
import '../features/tasks/viewmodels/task_viewmodel.dart';
import '../features/ai/providers/neuro_core_provider.dart';

/// 🤖 AI-007 MASTER COMMAND HANDLER
/// Interprets digital commands extracted from the LLM and triggers
/// synchronous side-effects in Flutter (Navigation, Database mutations, UI).
class AICommandHandler {
  
  /// Primary entry point triggered by WebSocket command stream
  static void execute(Map<String, dynamic> event, WidgetRef ref, BuildContext context) {
    final action = event['action'] as String? ?? '';
    final payload = event['payload'] as Map<String, dynamic>? ?? {};
    
    debugPrint('🚀 [AI-007 AGENT] Received Action: $action with payload: $payload');

    try {
      switch (action) {
        case 'TASK_CREATE':
          _handleHabitCreate(payload, ref);
          break;

        case 'TASK_DONE':
          _handleTaskComplete(payload, ref);
          break;

        case 'HABIT_DELETE':
          _handleHabitDelete(payload, ref);
          break;
        
        case 'UI_NAV':
          _handleNavigation(payload, context);
          break;
          
        case 'UI_TERMINAL':
          debugPrint('💡 [AI-007] Terminal UI manipulation requested.');
          break;

        default:
          if (action.startsWith('cmd:navigate:')) {
            final route = action.replaceAll('cmd:navigate:', '');
            context.push(route);
          } else {
            debugPrint('⚠️ [AI-007] Unrecognized Agent Command: $action');
          }
      }
    } catch (e) {
      debugPrint('🔥 [AI-007 ERROR] Execution failed: $e');
    }
  }

  // ── Specific Action Handlers ────────────────────────────

  /// ✅ Action: TASK_DONE
  /// Digitally strikes through a checklist item by target unique ID
  static void _handleTaskComplete(Map<String, dynamic> payload, WidgetRef ref) {
    final taskId = payload['id'] as String? ?? '';
    if (taskId.isEmpty || taskId == 'unknown') {
      debugPrint('⚠️ [AI-007] Refused execution: Invalid or missing target ID.');
      return;
    }

    debugPrint('✅ [AI-007] Firing atomic task completion for UUID: $taskId');
    
    // Target the exact instance and award base XP (10)
    ref.read(taskViewModelProvider.notifier).completeTask(taskId, 10);

    ScaffoldMessenger.of(ref.context).showSnackBar(
      SnackBar(
        content: const Text('🎯 AI-007: Operation Completed. Checklist purged!'),
        backgroundColor: Colors.green.shade800,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 🧨 Action: HABIT_DELETE
  /// Permanently eliminates a target ecosystem record and its spawned daily dependencies
  static void _handleHabitDelete(Map<String, dynamic> payload, WidgetRef ref) {
    final habitId = payload['id'] as String? ?? '';
    if (habitId.isEmpty || habitId == 'unknown') {
      debugPrint('⚠️ [AI-007] Refused deletion: Null pointer target.');
      return;
    }

    debugPrint('💣 [AI-007] Executing Total System Expunge for Habit ID: $habitId');
    
    // Atomically purge habit from backend
    ref.read(habitViewModelProvider.notifier).deleteHabit(habitId);

    ScaffoldMessenger.of(ref.context).showSnackBar(
      SnackBar(
        content: const Text('💥 AI-007: Target Eliminated. Database sanitized.'),
        backgroundColor: Colors.redAccent.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 📝 Action: HABIT_CREATE (Mapped from AI TASK_CREATE intent)
  /// Spawns a permanent atomic habit which dynamically feeds the daily task engine
  static void _handleHabitCreate(Map<String, dynamic> payload, WidgetRef ref) {
    final title = payload['title'] as String? ?? 'New Commitment';
    
    debugPrint('📝 [AI-007] Creating persistent habit record -> $title');
    
    // Trigger Habit Inception Protocol!
    ref.read(habitViewModelProvider.notifier).createHabit(
      title: title,
      description: 'Instantiated via Neural Core Voice Node (AI-007).',
      selectedDays: const [0, 1, 2, 3, 4, 5, 6], // Daily frequency default
      reminderTime: const TimeOfDay(hour: 9, minute: 0),
      icon: '🎯',
    );
    
    ScaffoldMessenger.of(ref.context).showSnackBar(
      SnackBar(
        content: Text('✅ AI-007: Instantiated new habit "$title"'),
        backgroundColor: Colors.cyanAccent.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 🧭 Action: UI_NAV
  /// Forces device routing engine to transition to target view
  static void _handleNavigation(Map<String, dynamic> payload, BuildContext context) {
    final route = payload['route'] as String? ?? '/dashboard';
    
    debugPrint('🧭 [AI-007] Performing forced navigational vector -> $route');
    
    // Ensure route starts with slash for GoRouter
    final formattedRoute = route.startsWith('/') ? route : '/$route';
    context.push(formattedRoute);
  }
}
