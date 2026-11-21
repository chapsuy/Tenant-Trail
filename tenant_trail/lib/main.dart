import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import 'features/log_issue/debug/log_issue_role_preview.dart';
import 'features/log_issue/log_issue.dart';

void main() {
  runApp(const MyApp());
}

// This standalone app has no registered-property service yet.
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
