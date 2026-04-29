import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/auth_service.dart';
import '../../../models/user_model.dart';
import '../../../core/constants/app_constants.dart';

// Provider for AuthService
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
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
  final AuthService _authService;

  AuthViewModel(this._authService) : super(const AuthViewModelState()) {
    // Listen to auth state changes
    _authService.authStateChanges.listen((user) {
      if (user != null) {
        _loadUserData();
      } else {
        state = state.copyWith(
          state: AuthState.unauthenticated,
          user: null,
        );
      }
    });
  }

  // Load user data
  Future<void> _loadUserData() async {
    try {
      state = state.copyWith(state: AuthState.loading);
      
      if (_authService.userId != null) {
        final userData = await _authService.getUserDataStream(_authService.userId!).first;
        state = state.copyWith(
          state: AuthState.authenticated,
          user: userData,
        );
      } else {
        state = state.copyWith(state: AuthState.unauthenticated);
      }
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: ErrorMessages.genericError,
      );
    }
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
      
      final user = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
      );
      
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

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      state = state.copyWith(state: AuthState.loading);
      
      await _authService.resetPassword(email);
      
      state = state.copyWith(state: AuthState.initial);
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Update user profile
  Future<void> updateProfile({
    String? name,
    String? photoUrl,
  }) async {
    try {
      await _authService.updateProfile(name: name, photoUrl: photoUrl);
      
      // Reload user data
      await _loadUserData();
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

  // Check if user is authenticated
  bool get isAuthenticated => state.state == AuthState.authenticated;

  // Get current user
  UserModel? get currentUser => state.user;

  // Get error message
  String? get errorMessage => state.errorMessage;

  // Get loading state
  bool get isLoading => state.state == AuthState.loading;
}

// Stream provider for user data
final userStreamProvider = StreamProvider<UserModel?>((ref) {
  final authService = ref.watch(authServiceProvider);
  final userId = authService.userId;
  
  if (userId != null) {
    return authService.getUserDataStream(userId);
  }
  
  return Stream.value(null);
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
