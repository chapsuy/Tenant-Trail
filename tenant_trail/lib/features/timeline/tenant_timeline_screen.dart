import 'widgets/timeline_background.dart';
import 'package:material_ui/material_ui.dart';
import 'data/mock_timeline_issues.dart';
import 'models/timeline_issue.dart';
import '../../core/theme/timeline_colors.dart';
import 'widgets/status_filter_button.dart';
import 'widgets/timeline_list.dart';

/// Tenant's Timeline: only the issues of the tenant's own unit.
class TenantTimelineScreen extends StatefulWidget {
  const TenantTimelineScreen({
    super.key,
    this.issues,
    this.onIssueTap,
  });

  /// Defaults to mock data until the API exists.
  final List<TimelineIssue>? issues;

  /// Called when a card is tapped. The Issue Details owner connects this.
  final ValueChanged<TimelineIssue>? onIssueTap;

  @override
  State<TenantTimelineScreen> createState() => _TenantTimelineScreenState();
}

class _TenantTimelineScreenState extends State<TenantTimelineScreen> {
  IssueStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final all = widget.issues ?? mockTenantIssues;
    final visible =
        all.where((i) => _filter == null || i.status == _filter).toList();

    return Scaffold(
      backgroundColor: TimelineColors.background,
      body: TimelineBackground(
       child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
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
            Expanded(
              child: TimelineList(
                issues: visible,
                role: TimelineRole.tenant,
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
