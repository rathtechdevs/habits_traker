import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/constants/app_constants.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  // Handle notification tap when app is in background
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  bool _isInitialized = false;
  String? _fcmToken;

  /// Initialize notification services
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Request permissions
      await _requestPermissions();

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Initialize Firebase messaging
      await _initializeFirebaseMessaging();

      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize notifications: $e');
    }
  }

  /// Request notification permissions
  Future<void> _requestPermissions() async {
    // Android permissions
    if (!kIsWeb) {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      await Permission.notification.request();
    }

    // iOS permissions
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('Notification permission status: ${settings.authorizationStatus}');
  }

  /// Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // Create notification channel for Android
    await _createNotificationChannel();
  }

  /// Create notification channel for Android
  Future<void> _createNotificationChannel() async {
    if (!kIsWeb) {
      const androidChannel = AndroidNotificationChannel(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        description: AppConstants.notificationChannelDescription,
        importance: Importance.high,
        enableLights: true,
        ledColor: Color(0xFF00FFFF),
        enableVibration: true,
        vibrationPattern: [0, 250, 250, 250],
      );

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(androidChannel);
    }
  }

  /// Initialize Firebase messaging
  Future<void> _initializeFirebaseMessaging() async {
    // Get FCM token
    _fcmToken = await _firebaseMessaging.getToken();
    debugPrint('FCM Token: $_fcmToken');

    // Listen for token refresh
    _firebaseMessaging.onTokenRefresh.listen((token) {
      _fcmToken = token;
      debugPrint('FCM Token refreshed: $token');
    });

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle message when app opens from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Check for initial message if app was opened from notification
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Received foreground message: ${message.messageId}');
    
    final notification = message.notification;
    if (notification != null) {
      _showLocalNotification(
        title: notification.title ?? 'NeuroHabit',
        body: notification.body ?? 'You have a new notification',
        payload: message.data.toString(),
      );
    }
  }

  /// Handle message when app opens from notification
  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('App opened from notification: ${message.messageId}');
    // Handle navigation based on message data
    _navigateToScreen(message.data);
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    if (response.payload != null) {
      // Parse payload and navigate
      _navigateToScreen({'data': response.payload});
    }
  }

  /// Navigate to screen based on notification data
  void _navigateToScreen(Map<String, dynamic> data) {
    // This would typically use a navigation service or router
    // For now, just log the navigation request
    debugPrint('Navigate to screen with data: $data');
  }

  /// Show local notification
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: AppConstants.notificationChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF00FFFF),
      ledColor: Color(0xFF00FFFF),
      enableLights: true,
      enableVibration: true,
      vibrationPattern: [0, 250, 250, 250],
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// Schedule habit reminder notification
  Future<void> scheduleHabitReminder({
    required String habitId,
    required String habitTitle,
    required DateTime scheduledTime,
    required String habitIcon,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        color: Color(0xFF00FFFF),
        ledColor: Color(0xFF00FFFF),
        enableLights: true,
        enableVibration: true,
        vibrationPattern: [0, 250, 250, 250],
        icon: '@mipmap/ic_launcher',
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        habitId.hashCode,
        'Habit Reminder',
        'Time to complete: $habitTitle',
        tz.TZDateTime.from(scheduledTime, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'habit:$habitId',
      );
    } catch (e) {
      debugPrint('Failed to schedule habit reminder: $e');
    }
  }

  /// Cancel scheduled notification
  Future<void> cancelNotification(int notificationId) async {
    await _notificationsPlugin.cancel(notificationId);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  /// Cancel habit reminder
  Future<void> cancelHabitReminder(String habitId) async {
    await _notificationsPlugin.cancel(habitId.hashCode);
  }

  /// Show task completion notification
  Future<void> showTaskCompletionNotification({
    required String habitTitle,
    required int xpEarned,
  }) async {
    await _showLocalNotification(
      title: 'Task Completed! 🎉',
      body: 'Great job! You earned $xpEarned XP for completing: $habitTitle',
      payload: 'task_completed',
    );
  }

  /// Show streak milestone notification
  Future<void> showStreakMilestoneNotification({
    required int streak,
    required String habitTitle,
  }) async {
    String message;
    if (streak == 7) {
      message = 'Amazing! You\'ve maintained a 7-day streak for: $habitTitle 🔥';
    } else if (streak == 30) {
      message = 'Incredible! 30-day streak for: $habitTitle 🚀';
    } else if (streak == 100) {
      message = 'Legendary! 100-day streak for: $habitTitle 💎';
    } else {
      message = 'Keep it up! $streak-day streak for: $habitTitle ⭐';
    }

    await _showLocalNotification(
      title: 'Streak Milestone! 🎯',
      body: message,
      payload: 'streak_milestone',
    );
  }

  /// Show level up notification
  Future<void> showLevelUpNotification({
    required int newLevel,
  }) async {
    await _showLocalNotification(
      title: 'Level Up! 🎊',
      body: 'Congratulations! You\'ve reached level $newLevel!',
      payload: 'level_up',
    );
  }

  /// Show achievement unlocked notification
  Future<void> showAchievementNotification({
    required String achievementTitle,
    required String achievementDescription,
  }) async {
    await _showLocalNotification(
      title: 'Achievement Unlocked! 🏆',
      body: '$achievementTitle: $achievementDescription',
      payload: 'achievement',
    );
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notificationsPlugin.pendingNotificationRequests();
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false;

    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      return await androidPlugin.areNotificationsEnabled();
    }

    return true; // Default to true for iOS
  }

  /// Get FCM token
  String? get fcmToken => _fcmToken;

  /// Check initialization status
  bool get isInitialized => _isInitialized;
}

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling a background message: ${message.messageId}');
  // You can handle background messages here
}
