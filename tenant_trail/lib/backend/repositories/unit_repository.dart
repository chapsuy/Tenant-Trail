import '../models/unit.dart';

abstract class UnitRepository {
  Future<Unit> createUnit({
    required String address,
    required String unitNumber,
    String? nickname,
  });

  Future<List<Unit>> listLandlordUnits();

  Future<Unit?> getTenantActiveUnit();
}
