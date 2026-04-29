import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/auth/views/signup_screen.dart';
import '../../features/dashboard/views/dashboard_screen.dart';
import '../../features/habits/views/habits_screen.dart';
import '../../features/tasks/views/tasks_screen.dart';
import '../../features/stats/views/stats_screen.dart';
import '../../features/auth/viewmodels/auth_viewmodel.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authViewModelProvider);
  
  return GoRouter(
    initialLocation: RouteConstants.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isAuthenticated = authState.state == AuthState.authenticated;
      final isSplashScreen = state.location == RouteConstants.splash;
      final isAuthScreen = state.location == RouteConstants.login || 
                           state.location == RouteConstants.signup;
      
      // Show splash screen while checking auth state
      if (authState.state == AuthState.initial && !isSplashScreen) {
        return RouteConstants.splash;
      }
      
      // Redirect to login if not authenticated and not on auth screen
      if (!isAuthenticated && !isAuthScreen && !isSplashScreen) {
        return RouteConstants.login;
      }
      
      // Redirect to dashboard if authenticated and on auth screen
      if (isAuthenticated && isAuthScreen) {
        return RouteConstants.dashboard;
      }
      
      return null;
    },
    routes: [
      // Splash Screen
      GoRoute(
        path: RouteConstants.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      
      // Authentication Routes
      GoRoute(
        path: RouteConstants.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      
      GoRoute(
        path: RouteConstants.signup,
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      
      // Main App Routes (Bottom Navigation)
      StatefulShellRoute.indexedStack(
        builder: (context, state, child) {
          return MainNavigationScreen(child: child);
        },
        branches: [
          // Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteConstants.dashboard,
                name: 'dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          
          // Habits
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteConstants.habits,
                name: 'habits',
                builder: (context, state) => const HabitsScreen(),
              ),
            ],
          ),
          
          // Tasks
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteConstants.tasks,
                name: 'tasks',
                builder: (context, state) => const TasksScreen(),
              ),
            ],
          ),
          
          // Stats
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteConstants.stats,
                name: 'stats',
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
        ],
      ),
      
      // Profile Route (Standalone)
      GoRoute(
        path: RouteConstants.profile,
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      
      // Settings Route (Standalone)
      GoRoute(
        path: RouteConstants.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
});

// Main Navigation Screen with Bottom Navigation
class MainNavigationScreen extends ConsumerWidget {
  final Widget child;
  
  const MainNavigationScreen({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = _calculateSelectedIndex(context);
    
    return Scaffold(
      body: child,
      bottomNavigationBar: _buildBottomNavigationBar(context, currentIndex),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).location;
    
    if (location.startsWith(RouteConstants.dashboard)) return 0;
    if (location.startsWith(RouteConstants.habits)) return 1;
    if (location.startsWith(RouteConstants.tasks)) return 2;
    if (location.startsWith(RouteConstants.stats)) return 3;
    
    return 0;
  }

  Widget _buildBottomNavigationBar(BuildContext context, int currentIndex) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.9),
        border: Border(
          top: BorderSide(
            color: AppTheme.primaryColor.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go(RouteConstants.dashboard);
              break;
            case 1:
              context.go(RouteConstants.habits);
              break;
            case 2:
              context.go(RouteConstants.tasks);
              break;
            case 3:
              context.go(RouteConstants.stats);
              break;
          }
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.secondaryTextColor,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology_outlined),
            activeIcon: Icon(Icons.psychology),
            label: 'Habits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt_outlined),
            activeIcon: Icon(Icons.task_alt),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Stats',
          ),
        ],
      ),
    );
  }
}

// Placeholder screens that will be implemented later
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.backgroundGradient,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Icon(
                Icons.psychology,
                size: 100,
                color: AppTheme.primaryColor,
              ),
              SizedBox(height: 24),
              // App Name
              Text(
                'NeuroHabit',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryTextColor,
                  letterSpacing: 2.0,
                ),
              ),
              SizedBox(height: 16),
              // Loading Indicator
              CircularProgressIndicator(
                color: AppTheme.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(
        child: Text('Profile Screen - Coming Soon'),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const Center(
        child: Text('Settings Screen - Coming Soon'),
      ),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final dynamic error;
  
  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.backgroundGradient,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 100,
                color: AppTheme.errorColor,
              ),
              const SizedBox(height: 24),
              const Text(
                'Oops! Something went wrong',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryTextColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                error?.toString() ?? 'Unknown error occurred',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.secondaryTextColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.go(RouteConstants.dashboard),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
