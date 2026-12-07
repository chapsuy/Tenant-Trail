import 'dart:async';
import 'dart:math';

import '../../models/enums.dart';
import '../../models/invite.dart';
import '../../models/unit.dart';
import '../../models/user_profile.dart';

class MockUnitMember {
  const MockUnitMember({
    required this.unitId,
    required this.tenantId,
    this.status = 'active',
  });

  final String unitId;
  final String tenantId;
  final String status;

  bool get isActive => status == 'active';
}

class MockStore {
  MockStore({
    String? initialUserId,
    Map<String, UserProfile>? profiles,
    Map<String, String>? passwordsByEmail,
    Map<String, Unit>? units,
    List<MockUnitMember>? unitMembers,
    Map<String, Invite>? invites,
    int initialIdCounter = 1,
    Random? random,
  }) : _currentUserId = initialUserId,
       profiles = profiles ?? {},
       passwordsByEmail = passwordsByEmail ?? {},
       units = units ?? {},
       unitMembers = List<MockUnitMember>.of(unitMembers ?? const []),
       invites = invites ?? {},
       _idCounter = initialIdCounter,
       _random = random ?? Random();

  static const demoLandlordEmail = 'landlord@tenanttrail.demo';
  static const demoTenantEmail = 'tenant@tenanttrail.demo';
  static const demoPassword = 'password123';
  static const demoInviteCode = '123456';
  static const demoWrongEmailCode = '654321';
  static const demoExpiredCode = '000000';
  static const demoOccupiedUnitCode = '999999';

  factory MockStore.seeded({String? initialUserId}) {
    const landlord = UserProfile(
      id: 'user-landlord-1',
      role: UserRole.landlord,
      fullName: 'Sarah Jenkins',
      email: demoLandlordEmail,
    );
    const tenant1 = UserProfile(
      id: 'user-tenant-1',
      role: UserRole.tenant,
      fullName: 'Mark Torres',
      email: demoTenantEmail,
    );
    const tenant2 = UserProfile(
      id: 'user-tenant-2',
      role: UserRole.tenant,
      fullName: 'Lena Cruz',
      email: 'lena@tenanttrail.demo',
    );

    const unit1 = Unit(
      id: 'unit-4b',
      landlordId: 'user-landlord-1',
      address: '1042 Maple Ave, Downtown',
      unitNumber: 'Unit 4B',
      nickname: 'Sunset Heights',
    );
    const unit2 = Unit(
      id: 'unit-12a',
      landlordId: 'user-landlord-1',
      address: '88 Pine Rd, Hillside',
      unitNumber: 'Unit 12A',
      nickname: 'Green Valley Estates',
    );
    const unit3 = Unit(
      id: 'unit-1c',
      landlordId: 'user-landlord-1',
      address: '1042 Maple Ave, Downtown',
      unitNumber: 'Unit 1C',
      nickname: 'Sunset Heights',
    );

    final now = DateTime.now().toUtc();
    final demoValidInvite = Invite(
      id: 'invite-demo-valid',
      code: demoInviteCode,
      unitId: unit3.id,
      // Empty email in Mock Mode acts as a wildcard demo code for single-device testing.
      tenantEmail: '',
      expiresAt: now.add(const Duration(days: 7)),
    );
    final demoWrongEmailInvite = Invite(
      id: 'invite-demo-wrong-email',
      code: demoWrongEmailCode,
      unitId: unit3.id,
      tenantEmail: 'other.person@example.com',
      expiresAt: now.add(const Duration(days: 7)),
    );
    final demoExpiredInvite = Invite(
      id: 'invite-demo-expired',
      code: demoExpiredCode,
      unitId: unit3.id,
      tenantEmail: '',
      expiresAt: now.subtract(const Duration(days: 1)),
    );
    final demoOccupiedInvite = Invite(
      id: 'invite-demo-occupied',
      code: demoOccupiedUnitCode,
      unitId: unit1.id,
      tenantEmail: '',
      expiresAt: now.add(const Duration(days: 7)),
    );

    return MockStore(
      initialUserId: initialUserId,
      profiles: {
        landlord.id: landlord,
        tenant1.id: tenant1,
        tenant2.id: tenant2,
      },
      passwordsByEmail: {
        landlord.email.toLowerCase(): demoPassword,
        tenant1.email.toLowerCase(): demoPassword,
        tenant2.email.toLowerCase(): demoPassword,
      },
      units: {unit1.id: unit1, unit2.id: unit2, unit3.id: unit3},
      unitMembers: const [
        MockUnitMember(unitId: 'unit-4b', tenantId: 'user-tenant-1'),
        MockUnitMember(unitId: 'unit-12a', tenantId: 'user-tenant-2'),
      ],
      invites: {
        demoValidInvite.id: demoValidInvite,
        demoWrongEmailInvite.id: demoWrongEmailInvite,
        demoExpiredInvite.id: demoExpiredInvite,
        demoOccupiedInvite.id: demoOccupiedInvite,
      },
    );
  }

  final Map<String, UserProfile> profiles;
  final Map<String, String> passwordsByEmail;
  final Map<String, Unit> units;
  final List<MockUnitMember> unitMembers;
  final Map<String, Invite> invites;

  final StreamController<String?> _authController =
      StreamController<String?>.broadcast();
  final Random _random;
  int _idCounter;
  String? _currentUserId;

  String? get currentUserId => _currentUserId;

  UserProfile? get currentProfile =>
      _currentUserId == null ? null : profiles[_currentUserId];

  Stream<String?> get authStateChanges => _authController.stream;

  void setCurrentUserId(String? userId) {
    _currentUserId = userId;
    if (!_authController.isClosed) {
      _authController.add(userId);
    }
  }

  UserProfile? findProfileByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final profile in profiles.values) {
      if (profile.email.trim().toLowerCase() == normalized) {
        return profile;
      }
    }
    return null;
  }

  String? activeUnitIdForTenant(String tenantId) {
    for (final member in unitMembers) {
      if (member.tenantId == tenantId && member.isActive) {
        return member.unitId;
      }
    }
    return null;
  }

  bool unitHasActiveTenant(String unitId) {
    return unitMembers.any(
      (member) => member.unitId == unitId && member.isActive,
    );
  }

  String nextId(String prefix) {
    final id = '$prefix-${_idCounter++}';
    return id;
  }

  String generateSixDigitCode() {
    final existingCodes = invites.values.map((invite) => invite.code).toSet();
    for (var attempt = 0; attempt < 100; attempt++) {
      final candidate = _random.nextInt(1000000).toString().padLeft(6, '0');
      if (!existingCodes.contains(candidate)) {
        return candidate;
      }
    }
    throw StateError('Unable to generate unique 6-digit invite code.');
  }

  void dispose() {
    _authController.close();
  }
}
