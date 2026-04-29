import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'shared/providers/router_provider.dart';
import 'providers/habit_provider.dart';
import 'providers/task_provider.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase only on non-web platforms
  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Initialize notifications (only on mobile)
    await NotificationService().initialize();
  }
  
  runApp(
    const ProviderScope(
      child: NeuroHabitApp(),
    ),
  );
}

class NeuroHabitApp extends ConsumerStatefulWidget {
  const NeuroHabitApp({super.key});

  @override
  ConsumerState<NeuroHabitApp> createState() => _NeuroHabitAppState();
}

class _NeuroHabitAppState extends ConsumerState<NeuroHabitApp> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      // Load habits and tasks from Firebase
      await ref.read(habitProvider.notifier).loadHabits();
      await ref.read(taskProvider.notifier).loadTasks();
      
      // Generate daily tasks if needed
      await ref.read(taskProvider.notifier).generateDailyTasks();
      
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('Failed to initialize data: $e');
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    
    if (!_isInitialized) {
      return MaterialApp(
        title: 'NeuroHabit',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const Scaffold(
          backgroundColor: Color(0xFF0A0A0A),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00FFFF)),
                ),
                SizedBox(height: 20),
                Text(
                  'Loading NeuroHabit...',
                  style: TextStyle(
                    color: Color(0xFF00FFFF),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    return MaterialApp.router(
      title: 'NeuroHabit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
