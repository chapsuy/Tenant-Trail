import '../models/enums.dart';
import '../models/user_profile.dart';

abstract class AuthRepository {
  /// Synchronously returns the currently signed-in user's ID, or `null` if signed out.
  String? get currentUserId;

  /// Emits the signed-in user ID (or `null` when signed out) whenever the auth session changes.
  Stream<String?> authStateChanges();

  Future<UserProfile> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  });

  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserProfile> signInWithGoogle();

  Future<void> signOut();

  Future<void> resetPassword(String email);

  Future<UserProfile?> getCurrentProfile();

  /// Sets `profiles.role` once for the signed-in user. Once set, changing role is blocked by both the database trigger and mock repository.
  Future<UserProfile> setRole(UserRole role);
  
  Future<bool> hasActiveUnit();
}
