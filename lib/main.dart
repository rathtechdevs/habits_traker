import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'dart:io'; // Added for launching subprocess
import 'core/theme/app_theme.dart';
import 'shared/providers/router_provider.dart';
import 'providers/habit_provider.dart';
import 'providers/task_provider.dart';
// Import provider specific types
import 'providers/habit_provider_mobile.dart';
import 'providers/task_provider_mobile.dart';
import 'services/web_notification_service.dart';

/// 🕵️‍♂️ AUTO-START BACKEND ENGINE
/// This automatically fires up the Python Neural Core in the background hidden,
/// ensuring user doesn't need any terminal windows open!
void _launchPythonBackendHidden() async {
  if (kIsWeb) return;
  if (!Platform.isWindows) return;

  try {
    // The absolute workspace root provided by user metadata
    const rootDir = r'd:\rath_tech_projects\rath_tech_habbit_tracker';
    final pythonScript = '$rootDir\\python_ai_core\\main.py';
    final workingDir = '$rootDir\\python_ai_core';

    if (await File(pythonScript).exists()) {
      debugPrint('🚀 AI CORE AUTOMATION: Spawning headless backend...');
      
      // Spawning detached python instance invisibly with environment variables inherited
      Process.start(
        'python', 
        [pythonScript],
        workingDirectory: workingDir,
        runInShell: true, // Keeps it silent and detached
        environment: {
          'PYTHONUTF8': '1' // Maintain encoding fix
        },
        mode: ProcessStartMode.detachedWithStdio // Ensures Flutter doesn't wait and it runs separate
      ).then((process) {
         debugPrint('✅ AI CORE INSTANCE ATTACHED SUCCESSFULLY (Headless).');
      });
    } else {
      debugPrint('⚠️ AI CORE FAILED: Script path not resolved. Local start needed.');
    }
  } catch (e) {
    debugPrint('❌ Process automation failure: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 🤖 FIRE THE AUTOPILOT!
  // Automatically spawns python in background hidden!
  _launchPythonBackendHidden();
  
  // Initialize web notification service
  await WebNotificationService().initialize();
  
  // Firebase is disabled for web testing
  debugPrint('Running NeuroHabit app in web mode (Firebase disabled)');
  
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
      // Firebase is disabled for web testing - skip data loading
      if (kIsWeb) {
        debugPrint('Web mode: Skipping Firebase data initialization');
      } else {
        // Mobile providers - would load from Firebase if available
        debugPrint('Mobile mode: Firebase data initialization would happen here');
      }
      
      debugPrint('Main: Data initialization complete, setting _isInitialized = true');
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
