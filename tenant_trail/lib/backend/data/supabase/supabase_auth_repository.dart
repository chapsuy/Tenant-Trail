import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/backend_exception.dart';
import '../../models/enums.dart';
import '../../models/user_profile.dart';
import '../../repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Stream<String?> authStateChanges() {
    return _client.auth.onAuthStateChange.map(
      (event) => event.session?.user.id,
    );
  }

  @override
  Future<UserProfile> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = fullName.trim();

    try {
      final response = await _client.auth.signUp(
        email: normalizedEmail,
        password: password,
        data: {'full_name': trimmedName},
      );
      final user = response.user;
      if (user == null) {
        throw const BackendException(
          'Could not create account. Please try again.',
        );
      }

      if (response.session == null) {
        throw const BackendException(
          'Account created! Please check your email to confirm your account before logging in.',
          code: 'EMAIL_CONFIRMATION_REQUIRED',
        );
      }

      final profile = await _waitForProfile(
        userId: user.id,
        fallbackEmail: normalizedEmail,
        fallbackFullName: trimmedName,
      );
      return profile;
    } on AuthException catch (error) {
      throw BackendException(_friendlyAuthError(error.message));
    } on PostgrestException catch (error) {
      throw BackendException(_friendlyPostgrestError(error.message));
    }
  }

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    try {
      final response = await _client.auth.signInWithPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const BackendException('Invalid email or password.');
      }

      final profile = await getCurrentProfile();
      if (profile != null) return profile;

      return UserProfile(
        id: user.id,
        fullName: (user.userMetadata?['full_name'] as String?) ?? '',
        email: user.email ?? normalizedEmail,
      );
    } on AuthException catch (error) {
      throw BackendException(_friendlyAuthError(error.message));
    } on PostgrestException catch (error) {
      throw BackendException(_friendlyPostgrestError(error.message));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (error) {
      throw BackendException(_friendlyAuthError(error.message));
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim().toLowerCase());
    } on AuthException catch (error) {
      throw BackendException(_friendlyAuthError(error.message));
    }
  }

  @override
  Future<UserProfile?> getCurrentProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      final row = await _client
          .from('profiles')
          .select('id, role, full_name, email, avatar_url')
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      return UserProfile.fromJson(row);
    } on PostgrestException catch (error) {
      throw BackendException(_friendlyPostgrestError(error.message));
    }
  }

  @override
  Future<UserProfile> setRole(UserRole role) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const BackendException(
        'You must be signed in to choose a role.',
        code: 'UNAUTHENTICATED',
      );
    }

    try {
      final row = await _client
          .from('profiles')
          .update({'role': role.dbValue})
          .eq('id', userId)
          .select('id, role, full_name, email, avatar_url')
          .single();
      return UserProfile.fromJson(row);
    } on PostgrestException catch (error) {
      throw BackendException(_friendlyPostgrestError(error.message));
    }
  }

  @override
  Future<bool> hasActiveUnit() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      final row = await _client
          .from('unit_members')
          .select('unit_id')
          .eq('tenant_id', userId)
          .eq('status', 'active')
          .limit(1)
          .maybeSingle();
      return row != null;
    } on PostgrestException catch (error) {
      throw BackendException(_friendlyPostgrestError(error.message));
    }
  }

  Future<UserProfile> _waitForProfile({
    required String userId,
    required String fallbackEmail,
    required String fallbackFullName,
  }) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final profile = await getCurrentProfile();
      if (profile != null) {
        if (profile.fullName.isEmpty && fallbackFullName.isNotEmpty) {
          final updated = await _client
              .from('profiles')
              .update({'full_name': fallbackFullName})
              .eq('id', userId)
              .select('id, role, full_name, email, avatar_url')
              .single();
          return UserProfile.fromJson(updated);
        }
        return profile;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    return UserProfile(
      id: userId,
      fullName: fallbackFullName,
      email: fallbackEmail,
    );
  }

  String _friendlyAuthError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Invalid email or password.';
    }
    if (lower.contains('user already registered') ||
        lower.contains('already been registered')) {
      return 'An account with this email already exists. Try logging in instead.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please confirm your email address before logging in.';
    }
    if (lower.contains('password should be at least')) {
      return 'Password must be at least 6 characters long.';
    }
    return raw;
  }

  String _friendlyPostgrestError(String raw) {
    if (raw.contains('ROLE_LOCKED')) {
      return 'Your role has already been set and cannot be changed.';
    }
    return raw;
  }
}
