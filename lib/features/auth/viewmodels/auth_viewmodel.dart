import 'dart:async';
import 'dart:io';
import 'dart:convert';
import '../../../services/mock_html.dart' if (dart.library.html) 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../services/firestore_service.dart';

// Mock auth service for web testing
class WebAuthService {
  final _authStateController = StreamController<UserModel?>.broadcast();
  bool _isAuthenticated = false;
  UserModel? _user;
  final String _localFile = '.auth_session';

  WebAuthService() {
    _loadPersistedUser();
  }

  void _loadPersistedUser() {
    try {
      String? email;
      String? name;

      if (kIsWeb) {
        email = html.window.localStorage['auth_email'];
        name = html.window.localStorage['auth_name'];
      } else {
        // Windows Native Persistence
        final file = File(_localFile);
        if (file.existsSync()) {
          final data = jsonDecode(file.readAsStringSync());
          email = data['email'];
          name = data['name'];
        }
      }

      if (email != null && name != null) {
        _user = UserModel(
          id: 'web-user-id',
          email: email,
          name: name,
          createdAt: DateTime.now(),
          lastActiveAt: DateTime.now(),
        );
        _isAuthenticated = true;
        _authStateController.add(_user);
      }
    } catch (e) {
      debugPrint('Error loading persisted user: $e');
    }
  }

  void _persistUser(String email, String name) {
    try {
      if (kIsWeb) {
        html.window.localStorage['auth_email'] = email;
        html.window.localStorage['auth_name'] = name;
      } else {
        // Windows Native Persistence
        final file = File(_localFile);
        file.writeAsStringSync(jsonEncode({
          'email': email,
          'name': name,
        }));
      }
    } catch (e) {
      debugPrint('Error persisting user: $e');
    }
  }

  void _clearPersistedUser() {
    try {
      if (kIsWeb) {
        html.window.localStorage.remove('auth_email');
        html.window.localStorage.remove('auth_name');
      } else {
        // Windows Native Persistence
        final file = File(_localFile);
        if (file.existsSync()) {
          file.deleteSync();
        }
      }
    } catch (e) {
      debugPrint('Error clearing persisted user: $e');
    }
  }

  // Stream to listen to auth state changes
  Stream<UserModel?> get authStateChanges {
    Timer.run(() => _authStateController.add(_user));
    return _authStateController.stream;
  }

  // Get current user
  UserModel? get currentUser => _user;

  // Get user ID
  String? get userId => _user?.id;

  // Check if user is authenticated
  bool get isAuthenticated => _isAuthenticated;

  /// Mock sign in
  Future<UserModel> signInWithEmailAndPassword(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    _user = UserModel(
      id: 'web-user-id',
      email: email,
      name: email.split('@').first,
      createdAt: DateTime.now(),
      lastActiveAt: DateTime.now(),
    );
    _isAuthenticated = true;
    _persistUser(email, _user!.name);
    _authStateController.add(_user);
    return _user!;
  }

  /// Mock sign up
  Future<UserModel> signUp(String email, String password, String displayName) async {
    await Future.delayed(const Duration(seconds: 1));
    _user = UserModel(
      id: 'web-user-id',
      email: email,
      name: displayName,
      createdAt: DateTime.now(),
      lastActiveAt: DateTime.now(),
    );
    _isAuthenticated = true;
    _persistUser(email, displayName);
    _authStateController.add(_user);
    return _user!;
  }

  /// Mock sign out
  Future<void> signOut() async {
    _user = null;
    _isAuthenticated = false;
    _clearPersistedUser();
    _authStateController.add(null);
  }

  /// Mock Google sign in
  Future<UserModel> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));
    _user = UserModel(
      id: 'web-google-user-id',
      email: 'webuser@gmail.com',
      name: 'Web Google User',
      createdAt: DateTime.now(),
      lastActiveAt: DateTime.now(),
    );
    _isAuthenticated = true;
    _persistUser(_user!.email, _user!.name);
    _authStateController.add(_user);
    return _user!;
  }
}

// Provider for WebAuthService
final authServiceProvider = Provider<WebAuthService>((ref) {
  return WebAuthService();
});

// Auth state enum
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

// Auth viewmodel state
class AuthViewModelState {
  final AuthState state;
  final UserModel? user;
  final String? errorMessage;

  const AuthViewModelState({
    this.state = AuthState.initial,
    this.user,
    this.errorMessage,
  });

  AuthViewModelState copyWith({
    AuthState? state,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthViewModelState(
      state: state ?? this.state,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Auth viewmodel provider
final authViewModelProvider = StateNotifierProvider<AuthViewModel, AuthViewModelState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthViewModel(authService);
});

class AuthViewModel extends StateNotifier<AuthViewModelState> {
  final WebAuthService _authService;

  AuthViewModel(this._authService) : super(
    AuthViewModelState(
      state: _authService.isAuthenticated ? AuthState.authenticated : AuthState.unauthenticated,
      user: _authService.currentUser,
    ),
  ) {
    // Listen to auth state changes
    _authService.authStateChanges.listen((user) {
      debugPrint('AuthViewModel: authStateChanges emitted user=$user');
      if (user != null) {
        state = state.copyWith(
          state: AuthState.authenticated,
          user: user,
        );
      } else {
        state = state.copyWith(
          state: AuthState.unauthenticated,
          user: null,
        );
      }
      debugPrint('AuthViewModel: state updated to ${state.state}');
    });
  }

  // Sign in with email and password
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    try {
      state = state.copyWith(state: AuthState.loading);
      
      final user = await _authService.signInWithEmailAndPassword(email, password);
      
      state = state.copyWith(
        state: AuthState.authenticated,
        user: user,
      );
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Register with email and password
  Future<void> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      state = state.copyWith(state: AuthState.loading);
      
      final user = await _authService.signUp(email, password, name);
      
      state = state.copyWith(
        state: AuthState.authenticated,
        user: user,
      );
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      state = state.copyWith(state: AuthState.loading);
      
      final user = await _authService.signInWithGoogle();
      
      state = state.copyWith(
        state: AuthState.authenticated,
        user: user,
      );
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
      state = state.copyWith(
        state: AuthState.unauthenticated,
        user: null,
      );
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Clear error state
  void clearError() {
    state = state.copyWith(
      state: AuthState.initial,
      errorMessage: null,
    );
  }

  // Update user state manually
  void updateUser(UserModel updatedUser) {
    state = state.copyWith(user: updatedUser);
    // Save user data to persistence
    final firestoreService = FirestoreService();
    firestoreService.saveUser(updatedUser);
  }

  // Award XP and handle N-Credits level up bonus
  void addXp(int amount) {
    if (state.user != null) {
      updateUser(state.user!.addXp(amount));
    }
  }

  // Award N-Credits
  void addCredits(int amount) {
    if (state.user != null) {
      updateUser(state.user!.addCredits(amount));
    }
  }

  // Check if user is authenticated
  bool get isAuthenticated => state.state == AuthState.authenticated;

  // Get current user
  UserModel? get currentUser => state.user;

  // Get error message
  String? get errorMessage => state.errorMessage;

  // Get loading state
  bool get isLoading => state.state == AuthState.loading;
}

// Stream provider for user data (simplified for web)
final userStreamProvider = StreamProvider<UserModel?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Provider for current user
final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authViewModelProvider);
  return authState.user;
});

// Provider for authentication status
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authViewModelProvider);
  return authState.state == AuthState.authenticated;
});
