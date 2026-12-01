import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_bottom_nav.dart';
import '../auth/auth_screen.dart';
import '../home/tenant/tenant_home_screen.dart';
import '../log_issue/log_issue.dart';
import '../timeline/tenant_timeline_screen.dart';
import '../timeline/data/mock_timeline_issues.dart';
import '../timeline/issue_details/models/issue_detail.dart';
import '../timeline/issue_details/open_issue_details.dart';
import '../timeline/models/timeline_issue.dart';

class TenantShell extends StatefulWidget {
  const TenantShell({super.key});

  @override
  State<TenantShell> createState() => _TenantShellState();
}

class _TenantShellState extends State<TenantShell> {
  int _index = 0;
  final List<TimelineIssue> _issues = List.of(mockTenantIssues);
  final Map<String, IssueDetail> _details = {};

  void _openLogIssue() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TenantLogIssueScreen()),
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
          const TenantHomeScreen(),
          TenantTimelineScreen(
              issues: _issues,
              onIssueTap: (issue) => openIssueDetails(
                context: context,
                issue: issue,
                role: DetailRole.tenant,
                cache: _details,
                onStatusChanged: (updated) => setState(() {
                  final i = _issues.indexWhere((x) => x.id == updated.id);
                  if (i != -1) _issues[i] = updated;
                }),
              ),
            ),
          _TenantProfilePlaceholder(onLogout: _logout),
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

class _TenantProfilePlaceholder extends StatelessWidget {
  const _TenantProfilePlaceholder({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCEFE4),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tenant profile is coming soon.'),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}