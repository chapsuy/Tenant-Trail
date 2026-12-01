// Personal preview entry. Runs the timeline + issue details without login or
// the real shell:
//   flutter run -t lib/dev/main_timeline.dart
//
// The bottom nav here is a PLACEHOLDER for previewing only.
// The real nav bar and role switching belong to the shell owner.
import 'package:material_ui/material_ui.dart';
import '../features/timeline/timeline.dart';

void main() => runApp(const _Preview());

class _Preview extends StatefulWidget {
  const _Preview();

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  final _navKey = GlobalKey<NavigatorState>();
  bool _landlord = true;
  late List<TimelineIssue> _landlordIssues;
  late List<TimelineIssue> _tenantIssues;

  @override
  void initState() {
    super.initState();
    _landlordIssues = List.of(mockLandlordIssues);
    _tenantIssues = List.of(mockTenantIssues);
  }

  // Timeline card tapped -> open Issue Details.
  void _openDetails(TimelineIssue issue) {
    _navKey.currentState!.push(
      MaterialPageRoute(
        builder: (_) => IssueDetailsScreen(
          role: _landlord ? DetailRole.landlord : DetailRole.tenant,
          detail: mockIssueDetail(
            id: issue.id,
            title: issue.title,
            unit: issue.unit,
            status: DetailStatus.values.byName(issue.status.name),
            urgency: DetailUrgency.values.byName(issue.priority.name),
            createdAt: issue.createdAt,
            reporterName: issue.tenantName,
          ),
          onChanged: _syncStatus,
        ),
      ),
    );
  }

  // Details changed -> update the status shown on the timeline card.
  void _syncStatus(IssueDetail d) {
    List<TimelineIssue> sync(List<TimelineIssue> list) => [
          for (final i in list)
            i.id == d.id
                ? TimelineIssue(
                    id: i.id,
                    title: i.title,
                    unit: i.unit,
                    tenantName: i.tenantName,
                    status: IssueStatus.values.byName(d.status.name),
                    priority: i.priority,
                    createdAt: i.createdAt,
                  )
                : i,
        ];

    setState(() {
      _landlordIssues = sync(_landlordIssues);
      _tenantIssues = sync(_tenantIssues);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(
        // Small bar only for switching roles while previewing.
        appBar: AppBar(
          toolbarHeight: 40,
          title: Text(
            _landlord ? 'Preview: landlord' : 'Preview: tenant',
            style: const TextStyle(fontSize: 13),
          ),
          actions: [
            Switch(
              value: _landlord,
              onChanged: (v) => setState(() => _landlord = v),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: _landlord
                  ? LandlordTimelineScreen(
                      issues: _landlordIssues,
                      onIssueTap: _openDetails,
                    )
                  : TenantTimelineScreen(
                      issues: _tenantIssues,
                      onIssueTap: _openDetails,
                    ),
            ),
            const Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: _PreviewBottomNav(selected: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating bottom nav: Home, Timeline, centre Log Issue, Profile.
class _PreviewBottomNav extends StatelessWidget {
  const _PreviewBottomNav({required this.selected});

  /// 0 = Home, 1 = Timeline, 3 = Profile
  final int selected;

  static const _active = Color(0xFFB5541C);
  static const _inactive = Color(0xFF2D302E);
  static const _green = Color(0xFF0F5C3A);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _item(Icons.home_outlined, 'Home', 0),
          _item(Icons.show_chart, 'Timeline', 1),
          _logIssue(),
          _item(Icons.person_outline, 'Profile', 3),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String label, int index) {
    final on = selected == index;
    final color = on ? _active : _inactive;
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: on ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          if (on)
            Container(
              width: 4,
              height: 4,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }

  // Centre button, raised above the bar.
  Widget _logIssue() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.translate(
            offset: const Offset(0, -12),
            child: Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: _green,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 30),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -8),
            child: const Text(
              'Log Issue',
              style: TextStyle(fontSize: 10, color: _inactive),
            ),
          ),
        ],
      ),
    );
  }
}