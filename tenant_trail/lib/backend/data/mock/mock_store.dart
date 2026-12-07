import 'dart:math';
import 'dart:typed_data';

import '../../models/enums.dart';
import '../../models/issue.dart';
import '../../models/issue_photo.dart';

class MockUserSession {
  const MockUserSession({
    required this.userId,
    required this.role,
    required this.fullName,
    this.avatarUrl,
  });

  final String userId;
  final UserRole role;
  final String fullName;
  final String? avatarUrl;
}

class MockUnitRecord {
  const MockUnitRecord({
    required this.id,
    required this.landlordId,
    this.tenantId,
    required this.unitNumber,
    required this.address,
    this.nickname,
  });

  final String id;
  final String landlordId;
  final String? tenantId;
  final String unitNumber;
  final String address;
  final String? nickname;
}

class MockStore {
  MockStore({
    required this.currentUser,
    Map<String, MockUnitRecord>? units,
    Map<String, MockUserSession>? users,
    Map<String, Issue>? issues,
    Map<String, IssuePhoto>? photos,
    Map<String, Uint8List>? photoBytes,
    int initialTicketCounter = 100,
    int initialIdCounter = 1,
  }) : units = units ?? {},
       users = users ?? {},
       issues = issues ?? {},
       photos = photos ?? {},
       photoBytes = photoBytes ?? {},
       _ticketCounter = initialTicketCounter,
       _idCounter = initialIdCounter;

  factory MockStore.seeded({UserRole initialRole = UserRole.landlord}) {
    const landlord = MockUserSession(
      userId: 'user-landlord-1',
      role: UserRole.landlord,
      fullName: 'Sarah Jenkins',
    );
    const tenant1 = MockUserSession(
      userId: 'user-tenant-1',
      role: UserRole.tenant,
      fullName: 'Mark Torres',
    );
    const tenant2 = MockUserSession(
      userId: 'user-tenant-2',
      role: UserRole.tenant,
      fullName: 'Lena Cruz',
    );

    final unit1 = MockUnitRecord(
      id: 'unit-4b',
      landlordId: landlord.userId,
      tenantId: tenant1.userId,
      unitNumber: 'Unit 4B',
      address: '1042 Maple Ave, Downtown',
      nickname: 'Sunset Heights',
    );
    final unit2 = MockUnitRecord(
      id: 'unit-12a',
      landlordId: landlord.userId,
      tenantId: tenant2.userId,
      unitNumber: 'Unit 12A',
      address: '88 Pine Rd, Hillside',
      nickname: 'Green Valley Estates',
    );
    final unit3 = MockUnitRecord(
      id: 'unit-1c',
      landlordId: landlord.userId,
      tenantId: null,
      unitNumber: 'Unit 1C',
      address: '1042 Maple Ave, Downtown',
      nickname: 'Sunset Heights',
    );

    final now = DateTime.now().toUtc();
    final seededIssues = <String, Issue>{
      'issue-1': Issue(
        id: 'issue-1',
        ticketNo: 'TT-0001',
        unitId: unit1.id,
        reportedBy: tenant1.userId,
        title: 'Plumbing: Kitchen sink pipe burst',
        category: 'Plumbing',
        urgency: Urgency.high,
        description: 'Water is leaking steadily under the kitchen sink.',
        status: IssueStatus.reported,
        isDraft: false,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        unitNumber: unit1.unitNumber,
        reporterName: tenant1.fullName,
      ),
      'issue-2': Issue(
        id: 'issue-2',
        ticketNo: 'TT-0002',
        unitId: unit2.id,
        reportedBy: tenant2.userId,
        title: 'Appliances: A/C maintenance check',
        category: 'Appliances',
        urgency: Urgency.mid,
        description: 'Bedroom air conditioner is blowing warm air.',
        status: IssueStatus.acknowledged,
        isDraft: false,
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 4)),
        unitNumber: unit2.unitNumber,
        reporterName: tenant2.fullName,
      ),
      'issue-3': Issue(
        id: 'issue-3',
        ticketNo: 'TT-0003',
        unitId: unit1.id,
        reportedBy: landlord.userId,
        title: 'Electrical: Hallway dimmer switch',
        category: 'Electrical',
        urgency: Urgency.low,
        description: 'Dimmer switch flickers occasionally at night.',
        status: IssueStatus.resolved,
        isDraft: false,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 1)),
        unitNumber: unit1.unitNumber,
        reporterName: landlord.fullName,
      ),
    };

    return MockStore(
      currentUser: initialRole == UserRole.landlord ? landlord : tenant1,
      users: {
        landlord.userId: landlord,
        tenant1.userId: tenant1,
        tenant2.userId: tenant2,
      },
      units: {unit1.id: unit1, unit2.id: unit2, unit3.id: unit3},
      issues: seededIssues,
      initialTicketCounter: 4,
      initialIdCounter: 10,
    );
  }

  MockUserSession currentUser;
  final Map<String, MockUserSession> users;
  final Map<String, MockUnitRecord> units;
  final Map<String, Issue> issues;
  final Map<String, IssuePhoto> photos;
  final Map<String, Uint8List> photoBytes;

  int _ticketCounter;
  int _idCounter;
  final Random _random = Random.secure();

  String nextId([String prefix = 'id']) {
    final seq = _idCounter++;
    final hex = _random.nextInt(0xFFFF).toRadixString(16).padLeft(4, '0');
    return '$prefix-$seq-$hex';
  }

  String nextTicketNo() {
    final number = _ticketCounter++;
    return 'TT-${number.toString().padLeft(4, '0')}';
  }

  bool canAccessUnit(MockUserSession user, String unitId) {
    final unit = units[unitId];
    if (unit == null) return false;
    return switch (user.role) {
      UserRole.landlord => unit.landlordId == user.userId,
      UserRole.tenant => unit.tenantId == user.userId,
    };
  }

  bool canReadIssue(MockUserSession user, Issue issue) {
    if (issue.isDraft) {
      return issue.reportedBy == user.userId;
    }
    return canAccessUnit(user, issue.unitId);
  }

  List<IssuePhoto> photosForIssue(String issueId) => [
    for (final photo in photos.values)
      if (photo.issueId == issueId) photo,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  String? currentTenantUnitId() {
    if (currentUser.role != UserRole.tenant) return null;
    for (final unit in units.values) {
      if (unit.tenantId == currentUser.userId) return unit.id;
    }
    return null;
  }

  List<MockUnitRecord> currentLandlordUnits() {
    if (currentUser.role != UserRole.landlord) return const [];
    return [
      for (final unit in units.values)
        if (unit.landlordId == currentUser.userId) unit,
    ];
  }
}
