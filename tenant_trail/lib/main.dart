import 'package:material_ui/material_ui.dart';
import 'features/onboarding/welcome_screen.dart';

void main() {
  runApp(const TenantTrailApp());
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
