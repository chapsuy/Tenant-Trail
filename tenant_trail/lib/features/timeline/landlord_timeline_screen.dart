import 'widgets/timeline_background.dart';
import 'package:material_ui/material_ui.dart';
import 'data/mock_timeline_issues.dart';
import 'models/timeline_issue.dart';
import '../../core/theme/timeline_colors.dart';
import 'widgets/status_filter_button.dart';
import 'widgets/timeline_list.dart';

/// Landlord's Timeline: issues across all units, with search by tenant name.
class LandlordTimelineScreen extends StatefulWidget {
  const LandlordTimelineScreen({
    super.key,
    this.issues,
    this.onIssueTap,
  });

  /// Defaults to mock data until the API exists.
  final List<TimelineIssue>? issues;

  /// Called when a card is tapped. The Issue Details owner connects this.
  final ValueChanged<TimelineIssue>? onIssueTap;

  @override
  State<LandlordTimelineScreen> createState() => _LandlordTimelineScreenState();
}

class _LandlordTimelineScreenState extends State<LandlordTimelineScreen> {
  IssueStatus? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = widget.issues ?? mockLandlordIssues;
    final q = _query.trim().toLowerCase();
    final visible = all.where((i) {
      final okStatus = _filter == null || i.status == _filter;
      final okQuery = q.isEmpty || i.tenantName.toLowerCase().contains(q);
      return okStatus && okQuery;
    }).toList();

    return Scaffold(
      backgroundColor: TimelineColors.background,
      body: TimelineBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Activity Timeline',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: TimelineColors.neutral,
                      ),
                    ),
                  ),
                  StatusFilterButton(
                    selected: _filter,
                    onChanged: (v) => setState(() => _filter = v),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: "Search tenant's name",
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: TimelineColors.tertiary,
                  ),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: TimelineList(
                issues: visible,
                role: TimelineRole.landlord,
                onIssueTap: widget.onIssueTap,
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
