import '../models/profile_models.dart';
import '../models/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile?> getCurrentProfile();

  Future<UserProfile> updateProfile({String? fullName, String? bio});

  Future<NotificationPrefs> getNotificationPrefs();

  Future<NotificationPrefs> updateNotificationPrefs({bool? push, bool? email});

  Future<List<LandlordManagedUnit>> listLandlordManagedUnits();

  Future<void> updateUnit({
    required String unitId,
    required String unitNumber,
    required String address,
    String? nickname,
  });

  /// Removes the active tenant from the unit if occupied, or deletes the vacant unit.
  Future<void> removeTenantOrUnit(String unitId);

  Future<TenantUnitDetails?> getTenantUnitDetails();

  Future<void> leaveCurrentUnit();
}
