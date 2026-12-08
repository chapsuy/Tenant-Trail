import '../../models/backend_exception.dart';
import '../../models/enums.dart';
import '../../models/invite.dart';
import '../../repositories/invite_repository.dart';
import 'mock_store.dart';

class MockInviteRepository implements InviteRepository {
  MockInviteRepository(this._store);

  final MockStore _store;

  @override
  Future<Invite> createInvite({
    required String unitId,
    required String tenantEmail,
  }) async {
    final profile = _store.currentProfile;
    if (profile == null) {
      throw const BackendException(
        'Please sign in before creating an invite.',
        code: 'UNAUTHENTICATED',
      );
    }
    if (profile.role != UserRole.landlord) {
      throw const BackendException(
        'Only landlords can create invite codes.',
        code: 'ROLE_NOT_LANDLORD',
      );
    }

    final unit = _store.units[unitId];
    if (unit == null || unit.landlordId != profile.id) {
      throw const BackendException(
        'Unit not found for your account.',
        code: 'UNIT_NOT_FOUND',
      );
    }

    final normalizedEmail = tenantEmail.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const BackendException('Please enter a valid tenant email.');
    }

    final invite = Invite(
      id: _store.nextId('invite'),
      code: _store.generateSixDigitCode(),
      unitId: unitId,
      tenantEmail: normalizedEmail,
      expiresAt: DateTime.now().toUtc().add(const Duration(days: 7)),
    );
    _store.invites[invite.id] = invite;
    return invite;
  }

  @override
  Future<Invite> resendInvite(String inviteId) async {
    final profile = _store.currentProfile;
    if (profile == null) {
      throw const BackendException(
        'Please sign in first.',
        code: 'UNAUTHENTICATED',
      );
    }

    final existing = _store.invites[inviteId];
    if (existing == null) {
      throw const BackendException(
        'Invite not found.',
        code: 'INVITE_NOT_FOUND',
      );
    }
    final unit = _store.units[existing.unitId];
    if (unit == null || unit.landlordId != profile.id) {
      throw const BackendException(
        'Invite does not belong to your unit.',
        code: 'INVITE_NOT_FOUND',
      );
    }
    if (existing.isUsed) {
      throw const BackendException(
        'This invite code has already been redeemed.',
        code: 'CODE_ALREADY_USED',
      );
    }

    final refreshed = Invite(
      id: existing.id,
      code: _store.generateSixDigitCode(),
      unitId: existing.unitId,
      tenantEmail: existing.tenantEmail,
      expiresAt: DateTime.now().toUtc().add(const Duration(days: 7)),
    );
    _store.invites[refreshed.id] = refreshed;
    return refreshed;
  }

  @override
  Future<String> redeemCode(String code) async {
    final profile = _store.currentProfile;
    if (profile == null) {
      throw const BackendException(
        'Please sign in before redeeming an invite code.',
        code: 'UNAUTHENTICATED',
      );
    }
    if (profile.role != UserRole.tenant) {
      throw const BackendException(
        'Only tenant accounts can redeem an invite code.',
        code: 'ROLE_NOT_TENANT',
      );
    }

    final cleanCode = code.trim();
    Invite? matched;
    for (final invite in _store.invites.values) {
      if (invite.code == cleanCode) {
        matched = invite;
        break;
      }
    }

    if (matched == null) {
      throw const BackendException(
        'Invalid invitation code. Please check with your landlord.',
        code: 'INVALID_CODE',
      );
    }
    if (matched.isUsed) {
      throw const BackendException(
        'This invitation code has already been used.',
        code: 'CODE_ALREADY_USED',
      );
    }
    if (matched.isExpired) {
      throw const BackendException(
        'This invitation code has expired. Ask your landlord for a new one.',
        code: 'CODE_EXPIRED',
      );
    }
    if (matched.tenantEmail.isNotEmpty &&
        matched.tenantEmail.trim().toLowerCase() !=
            profile.email.trim().toLowerCase()) {
      throw const BackendException(
        'This invitation code was sent to a different email address.',
        code: 'EMAIL_MISMATCH',
      );
    }
    if (_store.unitHasActiveTenant(matched.unitId)) {
      throw const BackendException(
        'This unit already has an active tenant.',
        code: 'UNIT_OCCUPIED',
      );
    }

    _store.invites[matched.id] = Invite(
      id: matched.id,
      code: matched.code,
      unitId: matched.unitId,
      tenantEmail: matched.tenantEmail,
      expiresAt: matched.expiresAt,
      usedAt: DateTime.now().toUtc(),
      usedBy: profile.id,
    );
    _store.unitMembers.add(
      MockUnitMember(unitId: matched.unitId, tenantId: profile.id),
    );
    return matched.unitId;
  }
}
