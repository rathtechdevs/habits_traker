import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/weekly_challenge_model.dart';
import '../features/auth/viewmodels/auth_viewmodel.dart';

// Default weekly challenges
final defaultWeeklyChallenges = [
  WeeklyChallenge(
    id: 'wc1',
    title: 'Habit Master',
    description: 'Complete 7 habits',
    icon: '🎯',
    requiredCount: 7,
    type: 'habits_completed',
    rewardCredits: 150,
    weekStartDate: DateTime.now().subtract(
      Duration(days: DateTime.now().weekday - 1),
    ),
    currentProgress: 0,
  ),
  WeeklyChallenge(
    id: 'wc2',
    title: 'Task Terminator',
    description: 'Complete 14 tasks',
    icon: '✅',
    requiredCount: 14,
    type: 'tasks_completed',
    rewardCredits: 150,
    weekStartDate: DateTime.now().subtract(
      Duration(days: DateTime.now().weekday - 1),
    ),
    currentProgress: 0,
  ),
  WeeklyChallenge(
    id: 'wc3',
    title: 'Perfect Streak',
    description: 'Maintain 3 active streaks',
    icon: '🔥',
    requiredCount: 3,
    type: 'streak_days',
    rewardCredits: 150,
    weekStartDate: DateTime.now().subtract(
      Duration(days: DateTime.now().weekday - 1),
    ),
    currentProgress: 0,
  ),
  WeeklyChallenge(
    id: 'wc4',
    title: 'Perfection',
    description: 'Complete 2 perfect days',
    icon: '💯',
    requiredCount: 2,
    type: 'perfect_days',
    rewardCredits: 150,
    weekStartDate: DateTime.now().subtract(
      Duration(days: DateTime.now().weekday - 1),
    ),
    currentProgress: 0,
  ),
];

class WeeklyChallengeState {
  final List<WeeklyChallenge> challenges;
  final List<String> completedChallenges;
  final String? errorMessage;

  const WeeklyChallengeState({
    this.challenges = const [],
    this.completedChallenges = const [],
    this.errorMessage,
  });

  WeeklyChallengeState copyWith({
    List<WeeklyChallenge>? challenges,
    List<String>? completedChallenges,
    String? errorMessage,
  }) {
    return WeeklyChallengeState(
      challenges: challenges ?? this.challenges,
      completedChallenges: completedChallenges ?? this.completedChallenges,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class WeeklyChallengeViewModel extends StateNotifier<WeeklyChallengeState> {
  final Ref _ref;

  WeeklyChallengeViewModel(this._ref)
    : super(WeeklyChallengeState(challenges: defaultWeeklyChallenges));

  // Update challenge progress
  void updateChallengeProgress(String challengeId, int newProgress) {
    final challenges = state.challenges.map((c) {
      if (c.id == challengeId) {
        return c.copyWith(currentProgress: newProgress);
      }
      return c;
    }).toList();

    state = state.copyWith(challenges: challenges);
  }

  // Complete a challenge and award credits
  void completeChallenge(String challengeId) {
    final challenge = state.challenges.firstWhere(
      (c) => c.id == challengeId,
      orElse: () => throw Exception('Challenge not found'),
    );

    if (state.completedChallenges.contains(challengeId)) {
      return; // Already completed
    }

    // Award credits for completing the challenge
    _ref
        .read(authViewModelProvider.notifier)
        .addCredits(challenge.rewardCredits);

    // Mark challenge as completed
    state = state.copyWith(
      completedChallenges: [...state.completedChallenges, challengeId],
    );
  }

  // Get this week's challenges
  List<WeeklyChallenge> getWeekChallenges() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    return state.challenges
        .where(
          (c) =>
              c.weekStartDate.isAtSameMomentAs(weekStart) ||
              c.weekStartDate.isAfter(
                    weekStart.subtract(const Duration(days: 1)),
                  ) &&
                  c.weekStartDate.isBefore(
                    weekStart.add(const Duration(days: 7)),
                  ),
        )
        .toList();
  }
}

final weeklyChallengeViewModelProvider =
    StateNotifierProvider<WeeklyChallengeViewModel, WeeklyChallengeState>((
      ref,
    ) {
      return WeeklyChallengeViewModel(ref);
    });
