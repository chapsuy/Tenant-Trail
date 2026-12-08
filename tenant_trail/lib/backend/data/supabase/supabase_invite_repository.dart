import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/backend_exception.dart';
import '../../models/invite.dart';
import '../../repositories/invite_repository.dart';

class SupabaseInviteRepository implements InviteRepository {
  SupabaseInviteRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Invite> createInvite({
    required String unitId,
    required String tenantEmail,
  }) async {
    try {
      final result = await _client.rpc(
        'create_invite',
        params: {
          'p_unit_id': unitId,
          'p_tenant_email': tenantEmail.trim().toLowerCase(),
        },
      );
      return _parseInvite(result);
    } on PostgrestException catch (error) {
      throw BackendException(_friendlyInviteError(error.message));
    }
  }

  @override
  Future<Invite> resendInvite(String inviteId) async {
    try {
      final result = await _client.rpc(
        'resend_invite',
        params: {'p_invite_id': inviteId},
      );
      return _parseInvite(result);
    } on PostgrestException catch (error) {
      throw BackendException(_friendlyInviteError(error.message));
    }
  }

  @override
  Future<String> redeemCode(String code) async {
    try {
      final result = await _client.rpc(
        'redeem_invite',
        params: {'p_code': code.trim()},
      );
      if (result is String && result.isNotEmpty) {
        return result;
      }
      throw const BackendException('Could not join unit. Please try again.');
    } on PostgrestException catch (error) {
      throw BackendException(_friendlyInviteError(error.message));
    }
  }

  Invite _parseInvite(dynamic result) {
    if (result is Map<String, dynamic>) {
      return Invite.fromJson(result);
    }
    if (result is List && result.isNotEmpty && result.first is Map) {
      return Invite.fromJson(Map<String, dynamic>.from(result.first as Map));
    }
    throw const BackendException('Unexpected response when creating invite.');
  }

  String _friendlyInviteError(String raw) {
    if (raw.contains('INVALID_CODE')) {
      return 'Invalid invitation code. Please check with your landlord.';
    }
    if (raw.contains('CODE_ALREADY_USED')) {
      return 'This invitation code has already been used.';
    }
    if (raw.contains('CODE_EXPIRED')) {
      return 'This invitation code has expired. Ask your landlord for a new one.';
    }
    if (raw.contains('EMAIL_MISMATCH')) {
      return 'This invitation code was sent to a different email address.';
    }
    if (raw.contains('UNIT_OCCUPIED')) {
      return 'This unit already has an active tenant.';
    }
    if (raw.contains('ROLE_NOT_TENANT')) {
      return 'Only tenant accounts can redeem an invite code.';
    }
    if (raw.contains('ROLE_NOT_LANDLORD')) {
      return 'Only landlord accounts can create invite codes.';
    }
    if (raw.contains('UNIT_NOT_FOUND')) {
      return 'Unit not found for your account.';
    }
    return raw;
  }
}
