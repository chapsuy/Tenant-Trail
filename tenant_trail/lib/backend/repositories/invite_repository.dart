import '../models/invite.dart';

abstract class InviteRepository {
  Future<Invite> createInvite({
    required String unitId,
    required String tenantEmail,
  });

  Future<Invite> resendInvite(String inviteId);

  /// Redeems a 6-digit invite code for the currently signed-in tenant and returns the joined `unit_id`.
  Future<String> redeemCode(String code);
}
