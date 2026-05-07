// Mock notification service for web testing
class WebNotificationService {
  static final WebNotificationService _instance = WebNotificationService._internal();
  factory WebNotificationService() => _instance;
  WebNotificationService._internal();

  bool _isInitialized = false;

  /// Initialize notification services (mock for web)
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Mock initialization for web
    await Future.delayed(const Duration(milliseconds: 100));
    _isInitialized = true;
    print('Web notification service initialized (mock)');
  }

  /// Show notification (mock for web)
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();
    
    // Mock notification for web - just print to console
    print('NOTIFICATION: $title - $body');
  }

  /// Schedule notification (mock for web)
  Future<void> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();
    
    // Mock scheduled notification for web
    print('SCHEDULED NOTIFICATION: $title - $body at $scheduledTime');
  }

  /// Cancel notification (mock for web)
  Future<void> cancelNotification(int id) async {
    print('Cancelled notification $id (mock)');
  }

  /// Cancel all notifications (mock for web)
  Future<void> cancelAllNotifications() async {
    print('Cancelled all notifications (mock)');
  }

  /// Check if notifications are enabled (mock for web)
  Future<bool> areNotificationsEnabled() async {
    return true; // Mock: always return true for web
  }

  /// Request permissions (mock for web)
  Future<bool> requestPermissions() async {
    return true; // Mock: always return true for web
  }
}
