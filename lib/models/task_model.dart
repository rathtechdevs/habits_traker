import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String habitId;
  final String userId;
  final DateTime date;
  final bool completed;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? notes;
  final int xpEarned;

  const TaskModel({
    required this.id,
    required this.habitId,
    required this.userId,
    required this.date,
    this.completed = false,
    this.completedAt,
    required this.createdAt,
    this.updatedAt,
    this.notes,
    this.xpEarned = 0,
  });

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel(
      id: doc.id,
      habitId: data['habitId'] ?? '',
      userId: data['userId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      completed: data['completed'] ?? false,
      completedAt: data['completedAt'] != null 
          ? (data['completedAt'] as Timestamp).toDate() 
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
      notes: data['notes'],
      xpEarned: data['xpEarned'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'habitId': habitId,
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'completed': completed,
      'completedAt': completedAt != null 
          ? Timestamp.fromDate(completedAt!) 
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null 
          ? Timestamp.fromDate(updatedAt!) 
          : null,
      'notes': notes,
      'xpEarned': xpEarned,
    };
  }

  TaskModel copyWith({
    String? id,
    String? habitId,
    String? userId,
    DateTime? date,
    bool? completed,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    int? xpEarned,
  }) {
    return TaskModel(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      completed: completed ?? this.completed,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      xpEarned: xpEarned ?? this.xpEarned,
    );
  }

  /// Mark task as completed
  TaskModel markCompleted({int xp = 10}) {
    return copyWith(
      completed: true,
      completedAt: DateTime.now(),
      updatedAt: DateTime.now(),
      xpEarned: xp,
    );
  }

  /// Mark task as incomplete
  TaskModel markIncomplete() {
    return copyWith(
      completed: false,
      completedAt: null,
      updatedAt: DateTime.now(),
      xpEarned: 0,
    );
  }

  /// Add notes to task
  TaskModel addNotes(String notes) {
    return copyWith(
      notes: notes,
      updatedAt: DateTime.now(),
    );
  }

  /// Check if task is for today
  bool isForToday() {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }

  /// Check if task is overdue
  bool isOverdue() {
    final now = DateTime.now();
    return date.isBefore(now) && !completed;
  }

  /// Check if task is due today
  bool isDueToday() {
    return isForToday() && !completed;
  }

  /// Get status text
  String get statusText {
    if (completed) return 'Completed';
    if (isOverdue()) return 'Overdue';
    if (isDueToday()) return 'Due Today';
    return 'Upcoming';
  }

  /// Get status color
  String get statusColor {
    if (completed) return 'success';
    if (isOverdue()) return 'error';
    if (isDueToday()) return 'warning';
    return 'info';
  }

  @override
  String toString() {
    return 'TaskModel(id: $id, habitId: $habitId, date: $date, completed: $completed)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
