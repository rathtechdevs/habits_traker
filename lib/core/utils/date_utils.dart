import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

class DateUtils {
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
  
  static String formatDisplayDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
  
  static String formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dateTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('HH:mm').format(dateTime);
  }
  
  static DateTime parseTime(String timeString) {
    return DateFormat('HH:mm').parse(timeString);
  }
  
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
  
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }
  
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
  
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return isSameDay(date, now);
  }
  
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }
  
  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return isSameDay(date, tomorrow);
  }
  
  static List<DateTime> getWeekDates(DateTime date) {
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
  }
  
  static List<DateTime> getMonthDates(DateTime date) {
    final year = date.year;
    final month = date.month;
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    
    return List.generate(
      lastDay.day,
      (index) => DateTime(year, month, index + 1),
    );
  }
  
  static int calculateStreak(List<DateTime> completedDates) {
    if (completedDates.isEmpty) return 0;
    
    // Sort dates in descending order
    final sortedDates = List<DateTime>.from(completedDates);
    sortedDates.sort((a, b) => b.compareTo(a));
    
    int streak = 0;
    DateTime currentDate = DateTime.now();
    
    for (int i = 0; i < sortedDates.length; i++) {
      final checkDate = startOfDay(currentDate.subtract(Duration(days: i)));
      
      if (i < sortedDates.length && 
          isSameDay(sortedDates[i], checkDate)) {
        streak++;
      } else {
        break;
      }
    }
    
    return streak;
  }
  
  static double calculateCompletionRate(
    List<DateTime> completedDates,
    List<DateTime> totalDates,
  ) {
    if (totalDates.isEmpty) return 0.0;
    
    int completedCount = 0;
    for (DateTime totalDate in totalDates) {
      if (completedDates.any((completedDate) => isSameDay(completedDate, totalDate))) {
        completedCount++;
      }
    }
    
    return completedCount / totalDates.length;
  }
  
  static String getDayName(int dayIndex) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[dayIndex - 1];
  }
  
  static String getShortDayName(int dayIndex) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[dayIndex - 1];
  }
  
  static int getDayIndex(String dayName) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days.indexOf(dayName) + 1;
  }
  
  static DateTime getNextOccurrence(List<int> days, TimeOfDay time) {
    final now = DateTime.now();
    DateTime nextDate = now;
    
    for (int i = 0; i < 7; i++) {
      final checkDate = now.add(Duration(days: i));
      if (days.contains(checkDate.weekday)) {
        nextDate = DateTime(
          checkDate.year,
          checkDate.month,
          checkDate.day,
          time.hour,
          time.minute,
        );
        
        if (nextDate.isAfter(now)) {
          break;
        }
      }
    }
    
    return nextDate;
  }
  
  static String getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }
}
