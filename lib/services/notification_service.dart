import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize() async {
    debugPrint("Stub NotificationService Initialized");
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    debugPrint("Show Notification: $title - $body");
  }

  Future<void> showStreakMilestoneNotification({
    required int streak,
    required String habitTitle,
  }) async {
    debugPrint("Show Milestone: $streak - $habitTitle");
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    debugPrint("Schedule Notification on $scheduledDate: $title - $body");
  }
}
