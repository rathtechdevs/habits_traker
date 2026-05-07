import 'dart:async';
import '../models/user_model.dart';

// Abstract interface for auth services
abstract class IAuthService {
  // Stream to listen to auth state changes
  Stream get authStateChanges;

  // Get current user
  dynamic get currentUser;

  // Get user ID
  String? get userId;

  // Check if user is authenticated
  bool get isAuthenticated;

  /// Sign in with email and password
  Future<UserModel> signInWithEmailAndPassword(String email, String password);

  /// Sign up
  Future<UserModel> signUp(String email, String password, String displayName);

  /// Sign out
  Future<void> signOut();

  /// Google sign in
  Future<UserModel> signInWithGoogle();
}
