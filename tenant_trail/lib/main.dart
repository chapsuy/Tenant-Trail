import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'backend/config/app_config.dart';
import 'backend/data/supabase/supabase_client.dart';
import 'features/onboarding/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  if (config.isCloud) {
    await initializeSupabaseClient(config);
  }
  runApp(const ProviderScope(child: TenantTrailApp()));
}

class TenantTrailApp extends StatelessWidget {
  const TenantTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tenant Trail',
      theme: ThemeData(
        fontFamily: 'Manrope',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF236138),
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}
