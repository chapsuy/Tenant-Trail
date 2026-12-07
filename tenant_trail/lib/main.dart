import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'backend/config/app_config.dart';
import 'backend/data/supabase/supabase_client.dart';
import 'features/log_issue/debug/log_issue_role_preview.dart';
import 'features/log_issue/log_issue.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  if (config.isCloud) {
    await initializeSupabaseClient(config);
  }
  runApp(const ProviderScope(child: MyApp()));
}

Future<List<RentalProperty>> _loadPreviewProperties() async => const [];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Tenant Trail',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
    home: kDebugMode
        ? const LogIssueRolePreview(loadProperties: _loadPreviewProperties)
        : const LandlordLogIssueScreen(loadProperties: _loadPreviewProperties),
  );
}
