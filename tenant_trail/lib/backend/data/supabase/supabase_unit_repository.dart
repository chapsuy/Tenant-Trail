import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/backend_exception.dart';
import '../../models/unit.dart';
import '../../repositories/unit_repository.dart';

class SupabaseUnitRepository implements UnitRepository {
  SupabaseUnitRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Unit> createUnit({
    required String address,
    required String unitNumber,
    String? nickname,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const BackendException(
        'Please sign in before creating a unit.',
        code: 'UNAUTHENTICATED',
      );
    }

    final trimmedNickname = nickname?.trim();

    try {
      final row = await _client
          .from('units')
          .insert({
            'landlord_id': userId,
            'address': address.trim(),
            'unit_number': unitNumber.trim(),
            'nickname': (trimmedNickname == null || trimmedNickname.isEmpty)
                ? null
                : trimmedNickname,
          })
          .select('id, landlord_id, address, unit_number, nickname')
          .single();
      return Unit.fromJson(row);
    } on PostgrestException catch (error) {
      throw BackendException(error.message);
    }
  }

  @override
  Future<List<Unit>> listLandlordUnits() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const [];

    try {
      final rows = await _client
          .from('units')
          .select('id, landlord_id, address, unit_number, nickname')
          .eq('landlord_id', userId)
          .order('created_at', ascending: false);
      return rows.map<Unit>((row) => Unit.fromJson(row)).toList();
    } on PostgrestException catch (error) {
      throw BackendException(error.message);
    }
  }

  @override
  Future<Unit?> getTenantActiveUnit() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      final member = await _client
          .from('unit_members')
          .select('unit_id')
          .eq('tenant_id', userId)
          .eq('status', 'active')
          .limit(1)
          .maybeSingle();
      if (member == null) return null;

      final unitRow = await _client
          .from('units')
          .select('id, landlord_id, address, unit_number, nickname')
          .eq('id', member['unit_id'] as String)
          .maybeSingle();
      if (unitRow == null) return null;
      return Unit.fromJson(unitRow);
    } on PostgrestException catch (error) {
      throw BackendException(error.message);
    }
  }
}
