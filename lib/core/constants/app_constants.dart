class AppConstants {
  // App Info
  static const String appName = 'NeuroHabit';
  static const String appVersion = '1.0.0';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String habitsCollection = 'habits';
  static const String tasksCollection = 'tasks';
  static const String analyticsCollection = 'analytics';
  
  // Habit Difficulty Levels
  static const List<String> difficultyLevels = ['Easy', 'Medium', 'Hard'];
  static const List<int> difficultyXp = [10, 20, 30];
  
  // Days of Week
  static const List<String> daysOfWeek = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  
  static const List<String> shortDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  
  // Time Formats
  static const String timeFormat = 'HH:mm';
  static const String dateFormat = 'yyyy-MM-dd';
  static const String displayDateFormat = 'MMM dd, yyyy';
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  
  // XP and Levels
  static const int xpPerLevel = 100;
  static const int maxLevel = 50;
  
  // Streak Bonuses
  static const Map<int, int> streakBonuses = {
    7: 50,   // Week streak
    30: 200, // Month streak
    100: 500, // 100 day streak
  };
  
  // Notification Settings
  static const String notificationChannelId = 'habit_reminders';
  static const String notificationChannelName = 'Habit Reminders';
  static const String notificationChannelDescription = 'Reminders for your daily habits';
  
  // AI API (mock for now)
  static const String aiApiUrl = 'https://api.neurohabit.ai/suggestions';
  static const String aiApiKey = 'your-api-key-here';
}

class RouteConstants {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  static const String habits = '/habits';
  static const String tasks = '/tasks';
  static const String stats = '/stats';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String createHabit = '/create-habit';
  static const String documentation = '/documentation';
}

class ErrorMessages {
  static const String networkError = 'Network error. Please check your connection.';
  static const String authError = 'Authentication failed. Please try again.';
  static const String genericError = 'Something went wrong. Please try again.';
  static const String noHabitsFound = 'No habits found. Create your first habit!';
  static const String noTasksToday = 'No tasks for today. Enjoy your free time!';
}

class SuccessMessages {
  static const String habitCreated = 'Habit created successfully!';
  static const String habitUpdated = 'Habit updated successfully!';
  static const String habitDeleted = 'Habit deleted successfully!';
  static const String taskCompleted = 'Task completed! Great job!';
  static const String loginSuccess = 'Welcome back!';
  static const String signupSuccess = 'Account created successfully!';
}
