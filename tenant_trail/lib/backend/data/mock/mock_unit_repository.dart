import '../../models/backend_exception.dart';
import '../../models/enums.dart';
import '../../models/unit.dart';
import '../../repositories/unit_repository.dart';
import 'mock_store.dart';

class MockUnitRepository implements UnitRepository {
  MockUnitRepository(this._store);

  final MockStore _store;

  @override
  Future<Unit> createUnit({
    required String address,
    required String unitNumber,
    String? nickname,
  }) async {
    final profile = _store.currentProfile;
    if (profile == null) {
      throw const BackendException(
        'Please sign in before creating a unit.',
        code: 'UNAUTHENTICATED',
      );
    }
    if (profile.role != UserRole.landlord) {
      throw const BackendException(
        'Only landlord accounts can create units.',
        code: 'ROLE_NOT_LANDLORD',
      );
    }

    final trimmedAddress = address.trim();
    final trimmedUnitNumber = unitNumber.trim();
    final trimmedNickname = nickname?.trim();

    if (trimmedAddress.isEmpty) {
      throw const BackendException('Property address is required.');
    }
    if (trimmedUnitNumber.isEmpty) {
      throw const BackendException('Unit number is required.');
    }

    final unit = Unit(
      id: _store.nextId('unit'),
      landlordId: profile.id,
      address: trimmedAddress,
      unitNumber: trimmedUnitNumber,
      nickname: (trimmedNickname == null || trimmedNickname.isEmpty)
          ? null
          : trimmedNickname,
    );
    _store.units[unit.id] = unit;
    return unit;
  }

  @override
  Future<List<Unit>> listLandlordUnits() async {
    final profile = _store.currentProfile;
    if (profile == null) return const [];
    return _store.units.values
        .where((unit) => unit.landlordId == profile.id)
        .toList(growable: false);
  }

  @override
  Future<Unit?> getTenantActiveUnit() async {
    final userId = _store.currentUserId;
    if (userId == null) return null;
    final unitId = _store.activeUnitIdForTenant(userId);
    if (unitId == null) return null;
    return _store.units[unitId];
  }
}
