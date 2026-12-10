import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/app_config.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/invite_repository.dart';
import '../../repositories/issue_repository.dart';
import '../../repositories/profile_repository.dart';
import '../../repositories/unit_repository.dart';
import 'supabase_auth_repository.dart';
import 'supabase_invite_repository.dart';
import 'supabase_issue_repository.dart';
import 'supabase_profile_repository.dart';
import 'supabase_unit_repository.dart';

import '../../repositories/issue_detail_repository.dart';
import 'supabase_issue_detail_repository.dart';

Future<SupabaseClient> initializeSupabaseClient(AppConfig config) async {
  config.validateCloudConfig();
  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabaseAnonKey,
  );
  return Supabase.instance.client;
}

IssueRepository createSupabaseIssueRepository(AppConfig config) {
  config.validateCloudConfig();
  return SupabaseIssueRepository(Supabase.instance.client);
}

IssueDetailRepository createSupabaseIssueDetailRepository(
  AppConfig config,
  IssueRepository issues,
) {
  config.validateCloudConfig();
  return SupabaseIssueDetailRepository(Supabase.instance.client, issues);
}

AuthRepository createSupabaseAuthRepository(AppConfig config) {
  config.validateCloudConfig();
  return SupabaseAuthRepository(
    Supabase.instance.client,
    googleWebClientId: config.googleWebClientId,
    googleIosClientId: config.googleIosClientId,
  );
}

UnitRepository createSupabaseUnitRepository(AppConfig config) {
  config.validateCloudConfig();
  return SupabaseUnitRepository(Supabase.instance.client);
}

InviteRepository createSupabaseInviteRepository(AppConfig config) {
  config.validateCloudConfig();
  return SupabaseInviteRepository(Supabase.instance.client);
}

ProfileRepository createSupabaseProfileRepository(AppConfig config) {
  config.validateCloudConfig();
  return SupabaseProfileRepository(Supabase.instance.client);
}
