import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/app_config.dart';
import 'data/mock/mock_auth_repository.dart';
import 'data/mock/mock_invite_repository.dart';
import 'data/mock/mock_profile_repository.dart';
import 'data/mock/mock_store.dart';
import 'data/mock/mock_unit_repository.dart';
import 'data/supabase/supabase_client.dart';
import 'models/enums.dart';
import 'models/user_profile.dart';
import 'repositories/auth_repository.dart';
import 'repositories/invite_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/unit_repository.dart';

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

final mockStoreProvider = Provider<MockStore>((ref) {
  final store = MockStore.seeded();
  ref.onDispose(store.dispose);
  return store;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isCloud) {
    return createSupabaseAuthRepository(config);
  }
  return MockAuthRepository(ref.watch(mockStoreProvider));
});

final unitRepositoryProvider = Provider<UnitRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isCloud) {
    return createSupabaseUnitRepository(config);
  }
  return MockUnitRepository(ref.watch(mockStoreProvider));
});

final inviteRepositoryProvider = Provider<InviteRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isCloud) {
    return createSupabaseInviteRepository(config);
  }
  return MockInviteRepository(ref.watch(mockStoreProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isCloud) {
    return createSupabaseProfileRepository(config);
  }
  return MockProfileRepository(ref.watch(mockStoreProvider));
});

final authStateProvider = StreamProvider<String?>((ref) async* {
  final authRepo = ref.watch(authRepositoryProvider);
  yield authRepo.currentUserId;
  yield* authRepo.authStateChanges();
});

final currentUserProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authRepo = ref.watch(authRepositoryProvider);
  final userId =
      ref.watch(authStateProvider).asData?.value ?? authRepo.currentUserId;
  if (userId == null) return null;
  return authRepo.getCurrentProfile();
});

enum AuthDestination {
  welcome,
  chooseRole,
  landlordHome,
  tenantHome,
  tenantJoinUnit,
}

/// Resolves where an authenticated (or signed-out) user should land.
Future<AuthDestination> resolveAuthDestination(AuthRepository authRepo) async {
  if (authRepo.currentUserId == null) {
    return AuthDestination.welcome;
  }
  final profile = await authRepo.getCurrentProfile();
  if (profile == null || profile.role == null) {
    return AuthDestination.chooseRole;
  }
  if (profile.role == UserRole.landlord) {
    return AuthDestination.landlordHome;
  }
  final hasUnit = await authRepo.hasActiveUnit();
  return hasUnit ? AuthDestination.tenantHome : AuthDestination.tenantJoinUnit;
}

/// Demo credentials exposed for Mock Mode UI convenience without importing
/// `backend/data/` from frontend screens.
class DemoAuthCredentials {
  const DemoAuthCredentials._();

  static const landlordEmail = MockStore.demoLandlordEmail;
  static const tenantEmail = MockStore.demoTenantEmail;
  static const password = MockStore.demoPassword;
  static const validInviteCode = MockStore.demoInviteCode;
}
