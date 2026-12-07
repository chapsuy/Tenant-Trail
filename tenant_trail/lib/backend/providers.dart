import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/app_config.dart';
import 'data/mock/mock_issue_repository.dart';
import 'data/mock/mock_store.dart';
import 'data/supabase/supabase_client.dart';
import 'models/enums.dart';
import 'repositories/issue_repository.dart';

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

final mockStoreProvider = Provider<MockStore>((ref) => MockStore.seeded());

final issueRepositoryProvider = Provider<IssueRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isCloud) {
    return createSupabaseIssueRepository(config);
  }
  return MockIssueRepository(ref.watch(mockStoreProvider));
});

typedef MockLandlordUnitSummary = ({
  String propertyId,
  String propertyName,
  String unitId,
  String unitName,
});

List<MockLandlordUnitSummary> loadMockLandlordUnits(
  ProviderContainer container,
) {
  if (container.read(appConfigProvider).isCloud) return const [];
  final store = container.read(mockStoreProvider);
  return [
    for (final unit in store.currentLandlordUnits())
      (
        propertyId: unit.nickname ?? unit.address,
        propertyName: unit.nickname ?? unit.address,
        unitId: unit.id,
        unitName: unit.unitNumber,
      ),
  ];
}

void ensureMockRoleSession(ProviderContainer container, UserRole role) {
  if (container.read(appConfigProvider).isCloud) return;
  final store = container.read(mockStoreProvider);
  if (store.currentUser.role == role) return;
  for (final user in store.users.values) {
    if (user.role == role) {
      store.currentUser = user;
      return;
    }
  }
}
