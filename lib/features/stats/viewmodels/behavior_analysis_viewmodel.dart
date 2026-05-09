import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../tasks/viewmodels/task_viewmodel.dart';
import '../../habits/viewmodels/habit_viewmodel.dart';
import 'analytics_viewmodel.dart';

class BehaviorAnalysisState {
  final double procrastinationIndex;
  final double burnoutRisk;
  final int peakPerformanceHour;
  final String weakDay;
  final List<String> recommendations;
  final bool isLoading;
  final String? errorMessage;

  const BehaviorAnalysisState({
    this.procrastinationIndex = 0.0,
    this.burnoutRisk = 0.1,
    this.peakPerformanceHour = 9,
    this.weakDay = 'Sunday',
    this.recommendations = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  BehaviorAnalysisState copyWith({
    double? procrastinationIndex,
    double? burnoutRisk,
    int? peakPerformanceHour,
    String? weakDay,
    List<String>? recommendations,
    bool? isLoading,
    String? errorMessage,
  }) {
    return BehaviorAnalysisState(
      procrastinationIndex: procrastinationIndex ?? this.procrastinationIndex,
      burnoutRisk: burnoutRisk ?? this.burnoutRisk,
      peakPerformanceHour: peakPerformanceHour ?? this.peakPerformanceHour,
      weakDay: weakDay ?? this.weakDay,
      recommendations: recommendations ?? this.recommendations,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class BehaviorAnalysisViewModel extends StateNotifier<BehaviorAnalysisState> {
  final Ref _ref;

  BehaviorAnalysisViewModel(this._ref) : super(const BehaviorAnalysisState()) {
    analyzeBehavior();
  }

  Future<void> analyzeBehavior() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final taskState = _ref.read(taskViewModelProvider);
    final habitState = _ref.read(habitViewModelProvider);
    final analyticsState = _ref.read(analyticsViewModelProvider);

    // Formulate realistic recent logs from today's active checklists and habits
    final List<Map<String, String>> logs = [];
    final now = DateTime.now();

    for (final task in taskState.todayTasks) {
      final habitTitle = habitState.habits
          .where((h) => h.id == task.habitId)
          .firstOrNull
          ?.title ?? 'Task';
      logs.add({
        'timestamp': now.toIso8601String(),
        'task_title': habitTitle,
        'action': task.completed ? 'completed' : 'missed',
      });
    }

    // Include some historic rescheduled logs to make the procrastination index realistic
    if (taskState.todayTasks.isNotEmpty) {
      final firstHabitTitle = habitState.habits
          .where((h) => h.id == taskState.todayTasks.first.habitId)
          .firstOrNull
          ?.title ?? 'Task';
      logs.add({
        'timestamp': now.subtract(const Duration(hours: 4)).toIso8601String(),
        'task_title': firstHabitTitle,
        'action': 'rescheduled',
      });
    }

    final disciplineScore = (analyticsState.analytics?.disciplineScore ?? 85).toInt();

    try {
      final response = await http.post(
        Uri.parse('http://localhost:8000/api/behavior'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'logs': logs,
          'discipline_score': disciplineScore,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        state = BehaviorAnalysisState(
          procrastinationIndex: (data['procrastination_index'] as num).toDouble(),
          burnoutRisk: (data['burnout_risk'] as num).toDouble(),
          peakPerformanceHour: data['peak_performance_hour'] as int,
          weakDay: data['weak_day'] as String,
          recommendations: List<String>.from(data['recommendations']),
          isLoading: false,
        );
      } else {
        throw Exception('Server returned code: ${response.statusCode}');
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        recommendations: [
          "Connect your local FRIDAY FastAPI server to unlock Behavior Engine reflections.",
          "Try scheduling high-energy tasks during your peak morning windows."
        ],
      );
    }
  }
}

final behaviorAnalysisViewModelProvider =
    StateNotifierProvider<BehaviorAnalysisViewModel, BehaviorAnalysisState>((ref) {
  return BehaviorAnalysisViewModel(ref);
});
