import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../tasks/viewmodels/task_viewmodel.dart';
import '../../habits/viewmodels/habit_viewmodel.dart';
import '../../stats/viewmodels/analytics_viewmodel.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../ai/services/ai_service.dart';
import '../../ai/views/ai_chat_screen.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/habit_model.dart';
import '../../../widgets/neon_button.dart';
import '../../../services/ai_core_socket.dart';
import '../../../services/ai_command_handler.dart';
import '../../../services/biometric_sensor_service.dart';
import '../../ai/widgets/ai_status_widget.dart';

import '../../ai/views/neuro_core_assistant_sheet.dart';
import '../../ai/providers/neuro_core_provider.dart';
import '../../ai/models/neuro_core_state.dart';
import '../../ai/widgets/neuro_orb_widget.dart';
import '../../ai/widgets/floating_cyber_terminal.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  String _aiSuggestion = '';
  bool _isLoadingAI = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.longAnimation,
      vsync: this,
    );
    _animationController.forward();
    _loadAISuggestion();

    // Listen for wake-word events from the Python AI Core via WebSocket
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Push live habit/task context to Python core
      ref.read(neuroCoreProvider.notifier).pushContextToCore();

      // Auto-show the assistant sheet when Python detects a wake word
      AICoreSocket().onWakeDetected.listen((msg) {
        if (mounted) {
          NeuroCoreAssistantHUD.show(context);
        }
      });

      // 🕵️‍♂️ [AI-007] Listen and execute agentic commands directly from the websocket!
      AICoreSocket().onCommand.listen((msg) {
        if (mounted) {
          // 🎯 Engage Motor Control Engine!
          AICommandHandler.execute(msg, ref, context);
        }
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadAISuggestion() async {
    setState(() => _isLoadingAI = true);

    try {
      final taskState = ref.read(taskViewModelProvider);
      final habitState = ref.read(habitViewModelProvider);
      final analyticsState = ref.read(analyticsViewModelProvider);
      final user = ref.read(currentUserProvider);

      // Award daily streak maintenance bonus
      await ref.read(taskViewModelProvider.notifier).awardDailyStreakBonus();

      final aiService = AIService();
      final suggestion = await aiService.generateDailySuggestion(
        habits: habitState.habits,
        analytics: analyticsState.analytics,
        todayCompletionRate: (taskState.todayCompletionRate * 100).round(),
        currentStreak: analyticsState.analytics?.currentStreak,
        user: user,
      );

      if (mounted) {
        setState(() {
          _aiSuggestion = suggestion;
          _isLoadingAI = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiSuggestion = 'Stay consistent and keep building your habits!';
          _isLoadingAI = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(taskViewModelProvider);
    final habitState = ref.watch(habitViewModelProvider);
    final analyticsState = ref.watch(analyticsViewModelProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      floatingActionButton:
          FloatingActionButton(
                onPressed: () {
                  NeuroCoreAssistantHUD.show(context);
                },
                backgroundColor: AppTheme.vaporwavePrimary,
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(
                    color: AppTheme.vaporwaveSecondary,
                    width: 1.5,
                  ),
                ),
                child: const Icon(Icons.hub, color: Colors.black, size: 28),
              )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .shimmer(duration: 2.seconds, color: Colors.white30)
              .scale(
                duration: 1.seconds,
                begin: const Offset(0.95, 0.95),
                end: const Offset(1.05, 1.05),
              ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppTheme.backgroundGradient,
              ),
            ),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: () async {
                  await ref.read(taskViewModelProvider.notifier).refresh();
                  await ref.read(habitViewModelProvider.notifier).refresh();
                  await ref.read(analyticsViewModelProvider.notifier).refresh();
                  await _loadAISuggestion();
                },
                color: AppTheme.primaryColor,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome Header
                      _buildWelcomeHeader(user),
                      const SizedBox(height: 24),

                      // Today's Progress Ring
                      _buildProgressRing(taskState),
                      // 🛸 Dynamic Real-Time AI Audio-Telemetry Stream HUD
                      _buildAIStreamingHUD(ref),
                      const SizedBox(height: 24),

                      // Quick Stats
                      _buildQuickStats(taskState, habitState, analyticsState),
                      const SizedBox(height: 24),

                      // Biometric Vitals HUD (Transcendent Core Phase 6)
                      _buildBiometricHUD(),
                      const SizedBox(height: 24),

                      // AI Suggestion Card
                      _buildAISuggestionCard(),
                      const SizedBox(height: 24),

                      // Today's Tasks Preview
                      _buildTodayTasksPreview(taskState, habitState),
                      const SizedBox(height: 24),

                      // Recent Habits
                      _buildRecentHabits(habitState),
                      const SizedBox(height: 24),

                      // Motivational Message
                      _buildMotivationalMessage(analyticsState),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Full Screen Cyberpunk AI Initialization Overlay
          const AIInitializationOverlay(),

          // 🛸 ADVANCED FLOATING TERMINAL HUD (Global Draggable & Resizable Control Window)
          if (ref.watch(neuroCoreProvider.select((s) => s.isTerminalPinned)))
            const FloatingCyberTerminal(),
        ],
      ),
    );
  }

  Widget _buildAIStreamingHUD(WidgetRef ref) {
    final aiState = ref.watch(neuroCoreProvider);
    
    // Only reveal this UI construct if active interactions exist.
    final isEngaged = aiState.assistantState != NeuroAssistantState.idle && 
                      aiState.assistantState != NeuroAssistantState.offline && 
                      aiState.assistantState != NeuroAssistantState.lowPowerListening && 
                      aiState.assistantState != NeuroAssistantState.cooldown;

    // If there's text to show, display even if returning to idle briefly so it doesn't flash-vanish.
    final hasData = aiState.currentTranscript.isNotEmpty || aiState.lastAIResponse.isNotEmpty;

    if (!isEngaged && !hasData) {
      return const SizedBox.shrink(); // Stealth mode when dormant
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.vaporwavePrimary.withOpacity(0.05),
            Colors.black38,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.vaporwavePrimary.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.vaporwavePrimary.withOpacity(0.1),
            blurRadius: 12,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.analytics_outlined, color: AppTheme.vaporwavePrimary, size: 16)
                    .animate(onPlay: (c)=> c.repeat(reverse: true)).shimmer(duration: 1.seconds),
                  const SizedBox(width: 8),
                  Text(
                    'LIVE NEURAL FEED: ${aiState.activeModel.toUpperCase()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              // Mini Visual Orb Variant to show action is live!
              SizedBox(
                width: 24,
                height: 24,
                child: NeuroOrbWidget(state: aiState.assistantState, size: 16),
              )
            ],
          ),
          const Divider(color: Colors.white12, height: 20),
          
          if (aiState.currentTranscript.isNotEmpty) ...[
            const Text(
              'CAPTURED INPUT >',
              style: TextStyle(color: AppTheme.vaporwavePrimary, fontSize: 7, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(
              '"${aiState.currentTranscript}"',
              style: const TextStyle(color: Colors.white70, fontSize: 11, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
          ],

          if (aiState.lastAIResponse.isNotEmpty) ...[
            const Text(
              'AI STREAM >',
              style: TextStyle(color: AppTheme.vaporwaveSecondary, fontSize: 7, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(
              aiState.lastAIResponse,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ] else if (aiState.assistantState == NeuroAssistantState.thinking)
             const Row(
               children: [
                 SizedBox(
                   width: 12,
                   height: 12,
                   child: CircularProgressIndicator(strokeWidth: 1, color: Colors.amber),
                 ),
                 SizedBox(width: 8),
                 Text('Synthesizing consciousness...', style: TextStyle(color: Colors.amber, fontSize: 10)),
               ],
             ).animate(onPlay:(c)=>c.repeat(reverse: true)).fadeOut(duration: 500.ms),

        ],
      ),
    ).animate().slideY(begin: -0.1, duration: 400.ms).fadeIn();
  }

  Widget _buildBiometricHUD() {
    final vitals = BiometricSensorService().getVitals();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B0C2B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.vaporwaveSecondary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.monitor_heart, color: AppTheme.vaporwaveSecondary, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'BIOMETRIC TRANSCENDENT CORE',
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: vitals.sleepQuality == 'OPTIMAL' ? AppTheme.vaporwavePrimary.withOpacity(0.1) : AppTheme.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  vitals.sleepQuality,
                  style: TextStyle(
                    color: vitals.sleepQuality == 'OPTIMAL' ? AppTheme.vaporwavePrimary : AppTheme.errorColor,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildVitalItem(Icons.bedtime, 'Sleep', '${vitals.sleepDuration.toStringAsFixed(1)}h'),
              _buildVitalItem(Icons.favorite, 'Pulse', '${vitals.heartRate} BPM'),
              _buildVitalItem(Icons.schedule, 'Focus', '${vitals.activeFocusHours.toStringAsFixed(1)}h'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVitalItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.vaporwavePrimary, size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildWelcomeHeader(user) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, ${user?.name ?? 'User'}!',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: FontWeight.bold,
                ),
              ).animate(controller: _animationController).fadeIn(),
              const SizedBox(height: 8),
              Text(
                'Ready to build some amazing habits today?',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.secondaryTextColor,
                ),
              )
              .animate(controller: _animationController)
              .fadeIn(delay: const Duration(milliseconds: 200)),
            ],
          ),
        ),
        const AIStatusWidget(),
      ],
    );
  }

  Widget _buildProgressRing(taskState) {
    final completionRate = taskState.todayCompletionRate;
    final completedTasks = taskState.completedTodayTasks.length;
    final totalTasks = taskState.todayTasks.length;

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
                        completionRate >= 0.8
                            ? AppTheme.successColor
                            : completionRate >= 0.5
                            ? AppTheme.warningColor
                            : AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(completionRate * 100).toInt()}%',
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(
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
                  _buildProgressItem(
                    'Completed',
                    '$completedTasks',
                    Icons.check_circle,
                    AppTheme.successColor,
                  ),
                  _buildProgressItem(
                    'Pending',
                    '${taskState.pendingTodayTasks.length}',
                    Icons.pending,
                    AppTheme.warningColor,
                  ),
                  _buildProgressItem(
                    'XP Earned',
                    '${taskState.todayXPEarned}',
                    Icons.star,
                    AppTheme.accentColor,
                  ),
                ],
              ),
            ],
          ),
        )
        .animate(controller: _animationController)
        .scale(
          duration: AppConstants.mediumAnimation,
          delay: const Duration(milliseconds: 400),
        );
  }

  Widget _buildProgressItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppTheme.secondaryTextColor),
        ),
      ],
    );
  }

  Widget _buildQuickStats(taskState, habitState, analyticsState) {
    return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              'Current Streak',
              '${analyticsState.analytics?.currentStreak ?? 0}',
              Icons.local_fire_department,
              AppTheme.secondaryColor,
            ),
            _buildStatCard(
              'Active Habits',
              '${habitState.activeHabits.length}',
              Icons.psychology,
              AppTheme.primaryColor,
            ),
            _buildStatCard(
              'Completion Rate',
              '${((analyticsState.analytics?.completionRate ?? 0.0) * 100).toInt()}%',
              Icons.trending_up,
              AppTheme.successColor,
            ),
            _buildStatCard(
              'Total XP',
              '${analyticsState.analytics?.totalXpEarned ?? 0}',
              Icons.star,
              AppTheme.accentColor,
            ),
          ],
        )
        .animate(controller: _animationController)
        .fadeIn(delay: const Duration(milliseconds: 600));
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppTheme.secondaryTextColor),
          ),
        ],
      ),
    );
  }

  Widget _buildAISuggestionCard() {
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
                  Icon(
                    Icons.psychology,
                    color: AppTheme.secondaryColor,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'AI Insight',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const Spacer(),
                  if (!_isLoadingAI)
                    IconButton(
                      onPressed: _loadAISuggestion,
                      icon: const Icon(
                        Icons.refresh,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isLoadingAI)
                const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.secondaryColor,
                  ),
                )
              else
                Text(
                  _aiSuggestion,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.primaryTextColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
        )
        .animate(controller: _animationController)
        .fadeIn(delay: const Duration(milliseconds: 800));
  }

  Widget _buildTodayTasksPreview(taskState, habitState) {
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
                ...todayTasks.map(
                  (task) => _buildTaskPreview(task, habitState),
                ),
            ],
          ),
        )
        .animate(controller: _animationController)
        .fadeIn(delay: const Duration(milliseconds: 1000));
  }

  Widget _buildTaskPreview(task, habitState) {
    final habits = habitState.habits;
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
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
                    size: 12,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Text(
                  '${habit.icon ?? '🎯'} ',
                  style: const TextStyle(fontSize: 16),
                ),
                Expanded(
                  child: Text(
                    habit.title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
          ),
          if (task.completed)
            const Icon(
              Icons.check_circle,
              color: AppTheme.successColor,
              size: 20,
            ),
        ],
      ),
    );
  }

  Widget _buildRecentHabits(habitState) {
    final recentHabits = habitState.habits.take(3).toList();

    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardColor.withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.accentColor.withOpacity(0.2),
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
                    'Recent Habits',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.primaryTextColor,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/habits'),
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (recentHabits.isEmpty)
                Text(
                  'No habits yet. Create your first habit!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                )
              else
                ...recentHabits.map((habit) => _buildHabitPreview(habit)),
            ],
          ),
        )
        .animate(controller: _animationController)
        .fadeIn(delay: const Duration(milliseconds: 1200));
  }

  Widget _buildHabitPreview(habit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: habit.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                habit.icon ?? '💪',
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.primaryTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Streak: ${habit.streak} days',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                ),
              ],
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

  Widget _buildMotivationalMessage(analyticsState) {
    final message =
        analyticsState.analytics?.getMotivationalMessage() ??
        'Every day is a new opportunity to grow!';

    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.1),
                AppTheme.secondaryColor.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.lightbulb, color: AppTheme.primaryColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.primaryTextColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        )
        .animate(controller: _animationController)
        .fadeIn(delay: const Duration(milliseconds: 1400));
  }
}
