import '../../models/backend_exception.dart';
import '../../models/enums.dart';
import '../../models/user_profile.dart';
import '../../repositories/auth_repository.dart';
import 'mock_store.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._store);

  final MockStore _store;

  @override
  String? get currentUserId => _store.currentUserId;

  @override
  Stream<String?> authStateChanges() => _store.authStateChanges;

  @override
  Future<UserProfile> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = fullName.trim();

    if (trimmedName.isEmpty) {
      throw const BackendException('Please enter your full name.');
    }
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const BackendException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const BackendException(
        'Password must be at least 6 characters long.',
      );
    }
    if (_store.findProfileByEmail(normalizedEmail) != null) {
      throw const BackendException(
        'An account with this email already exists. Try logging in instead.',
        code: 'EMAIL_EXISTS',
      );
    }

    final userId = _store.nextId('user');
    final profile = UserProfile(
      id: userId,
      fullName: trimmedName,
      email: normalizedEmail,
      role: null,
    );
    _store.profiles[userId] = profile;
    _store.passwordsByEmail[normalizedEmail] = password;
    _store.setCurrentUserId(userId);
    return profile;
  }

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final profile = _store.findProfileByEmail(normalizedEmail);
    final savedPassword = _store.passwordsByEmail[normalizedEmail];

    if (profile == null || savedPassword == null || savedPassword != password) {
      throw const BackendException(
        'Invalid email or password.',
        code: 'INVALID_CREDENTIALS',
      );
    }

    _store.setCurrentUserId(profile.id);
    return profile;
  }

  @override
  Future<UserProfile> signInWithGoogle() async {
    const email = 'google.user@tenanttrail.dev';
    var profile = _store.findProfileByEmail(email);
    if (profile == null) {
      final userId = _store.nextId('user');
      profile = UserProfile(
        id: userId,
        fullName: 'Google User',
        email: email,
        role: null,
      );
      _store.profiles[userId] = profile;
    }
    _store.setCurrentUserId(profile.id);
    return profile;
  }

  @override
  Future<void> signOut() async {
    _store.setCurrentUserId(null);
  }

  @override
  Future<void> resetPassword(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const BackendException('Please enter a valid email address.');
    }
    // No-op in mock mode (simulates sending a reset email).
  }

  @override
  Future<UserProfile?> getCurrentProfile() async {
    return _store.currentProfile;
  }

  @override
  Future<UserProfile> setRole(UserRole role) async {
    final current = _store.currentProfile;
    if (current == null) {
      throw const BackendException(
        'You must be signed in to choose a role.',
        code: 'UNAUTHENTICATED',
      );
    }
    if (current.role != null && current.role != role) {
      throw const BackendException(
        'Your role has already been set and cannot be changed.',
        code: 'ROLE_LOCKED',
      );
    }

    final updated = current.copyWith(role: role);
    _store.profiles[current.id] = updated;
    return updated;
  }

  @override
  Future<bool> hasActiveUnit() async {
    final userId = _store.currentUserId;
    if (userId == null) return false;
    return _store.activeUnitIdForTenant(userId) != null;
  }
}
