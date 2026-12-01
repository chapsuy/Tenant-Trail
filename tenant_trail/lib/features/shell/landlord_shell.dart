import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_bottom_nav.dart';
import '../auth/auth_screen.dart';
import '../home/landlord/landlord_home_screen.dart';
import '../log_issue/log_issue.dart';
import '../profile/landlord/landlord_profile_screen.dart';
import '../timeline/landlord_timeline_screen.dart';

class LandlordShell extends StatefulWidget {
  const LandlordShell({super.key});

  @override
  State<LandlordShell> createState() => _LandlordShellState();
}

class _LandlordShellState extends State<LandlordShell> {
  int _index = 0;

  // Placeholder until the property service exists.
  Future<List<RentalProperty>> _loadProperties() async => const [];

  void _openLogIssue() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LandlordLogIssueScreen(loadProperties: _loadProperties),
      ),
    );
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          LandlordHomeScreen(
            onProfilePressed: () => setState(() => _index = 2),
          ),
          LandlordTimelineScreen(
            // Placeholder until Issue Details is connected.
            onIssueTap: (_) => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Issue details coming soon.')),
            ),
          ),
          LandlordProfileScreen(onLogout: _logout),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        onTabSelected: (i) => setState(() => _index = i),
        onLogIssuePressed: _openLogIssue,
      ),
    );
  }
}