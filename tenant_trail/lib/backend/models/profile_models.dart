import 'invite.dart';
import 'unit.dart';
import 'user_profile.dart';

class NotificationPrefs {
  const NotificationPrefs({
    required this.userId,
    required this.push,
    required this.email,
  });

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) {
    return NotificationPrefs(
      userId: json['user_id'] as String,
      push: (json['push'] as bool?) ?? true,
      email: (json['email'] as bool?) ?? true,
    );
  }

  final String userId;
  final bool push;
  final bool email;

  NotificationPrefs copyWith({bool? push, bool? email}) {
    return NotificationPrefs(
      userId: userId,
      push: push ?? this.push,
      email: email ?? this.email,
    );
  }
}

class LandlordManagedUnit {
  const LandlordManagedUnit({
    required this.unit,
    this.activeTenant,
    this.pendingInvite,
  });

  final Unit unit;
  final UserProfile? activeTenant;
  final Invite? pendingInvite;

  bool get isActive => activeTenant != null;

  String get displayTitle {
    final nick = unit.nickname?.trim();
    if (nick != null && nick.isNotEmpty) {
      return '${unit.unitNumber} - $nick';
    }
    return '${unit.unitNumber} - ${unit.address}';
  }

  String get tenantLabel {
    if (activeTenant != null) {
      return activeTenant!.fullName.isNotEmpty
          ? activeTenant!.fullName
          : activeTenant!.email;
    }
    if (pendingInvite != null && pendingInvite!.tenantEmail.isNotEmpty) {
      return pendingInvite!.tenantEmail;
    }
    return 'Pending Invite';
  }
}

class TenantUnitDetails {
  const TenantUnitDetails({required this.unit, required this.landlord});

  final Unit unit;
  final UserProfile landlord;
}
