import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_bottom_nav.dart';
import '../auth/auth_screen.dart';
import '../home/landlord/landlord_home_screen.dart';
import '../log_issue/log_issue.dart';
import '../profile/landlord/landlord_profile_screen.dart';
import '../timeline/landlord_timeline_screen.dart';
import '../timeline/data/mock_timeline_issues.dart';
import '../timeline/issue_details/models/issue_detail.dart';
import '../timeline/issue_details/open_issue_details.dart';
import '../timeline/models/timeline_issue.dart';
class LandlordShell extends StatefulWidget {
  const LandlordShell({super.key});

  @override
  State<LandlordShell> createState() => _LandlordShellState();
}

class _LandlordShellState extends State<LandlordShell> {
  int _index = 0;
  final List<TimelineIssue> _issues = List.of(mockLandlordIssues);
  final Map<String, IssueDetail> _details = {};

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
              issues: _issues,
              onIssueTap: (issue) => openIssueDetails(
                context: context,
                issue: issue,
                role: DetailRole.landlord,
                cache: _details,
                onStatusChanged: (updated) => setState(() {
                  final i = _issues.indexWhere((x) => x.id == updated.id);
                  if (i != -1) _issues[i] = updated;
                }),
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