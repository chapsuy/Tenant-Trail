import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/app_config.dart';
import '../../repositories/issue_repository.dart';
import 'supabase_issue_repository.dart';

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
