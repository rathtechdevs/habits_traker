class WeeklyChallenge {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int requiredCount;
  final String
  type; // 'habits_completed', 'tasks_completed', 'perfect_days', 'streak_days'
  final int rewardCredits;
  final DateTime weekStartDate;
  final int currentProgress;
  final bool completed;

  const WeeklyChallenge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requiredCount,
    required this.type,
    required this.rewardCredits,
    required this.weekStartDate,
    this.currentProgress = 0,
    this.completed = false,
  });

  double get progressPercentage {
    if (requiredCount == 0) return 0.0;
    return (currentProgress / requiredCount).clamp(0.0, 1.0);
  }

  bool get isCompleted => currentProgress >= requiredCount;

  factory WeeklyChallenge.fromMap(Map<String, dynamic> data) {
    return WeeklyChallenge(
      id: data['id'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      icon: data['icon'] ?? '🎯',
      requiredCount: data['requiredCount'] ?? 0,
      type: data['type'] ?? '',
      rewardCredits: data['rewardCredits'] ?? 0,
      weekStartDate: DateTime.parse(data['weekStartDate']),
      currentProgress: data['currentProgress'] ?? 0,
      completed: data['completed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'requiredCount': requiredCount,
      'type': type,
      'rewardCredits': rewardCredits,
      'weekStartDate': weekStartDate.toIso8601String(),
      'currentProgress': currentProgress,
      'completed': completed,
    };
  }

  WeeklyChallenge copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    int? requiredCount,
    String? type,
    int? rewardCredits,
    DateTime? weekStartDate,
    int? currentProgress,
    bool? completed,
  }) {
    return WeeklyChallenge(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      requiredCount: requiredCount ?? this.requiredCount,
      type: type ?? this.type,
      rewardCredits: rewardCredits ?? this.rewardCredits,
      weekStartDate: weekStartDate ?? this.weekStartDate,
      currentProgress: currentProgress ?? this.currentProgress,
      completed: completed ?? this.completed,
    );
  }

  @override
  String toString() =>
      'WeeklyChallenge(id: $id, title: $title, progress: $currentProgress/$requiredCount)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeeklyChallenge && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
