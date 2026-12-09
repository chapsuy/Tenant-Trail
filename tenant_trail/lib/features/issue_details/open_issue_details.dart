import 'package:material_ui/material_ui.dart';

import '../timeline/models/timeline_issue.dart';
import 'data/mock_issue_details.dart';
import 'issue_details_screen.dart';
import 'models/issue_detail.dart';

/// Opens Issue Details for a timeline card.
///
/// [cache] keeps the edited details (notes, schedule, status) for the session,
/// so reopening an issue shows what was changed. [onStatusChanged] hands back
/// an updated timeline card so the list can show the new status.
Future<void> openIssueDetails({
  required BuildContext context,
  required TimelineIssue issue,
  required DetailRole role,
  required Map<String, IssueDetail> cache,
  required ValueChanged<TimelineIssue> onStatusChanged,
}) {
  final detail = cache[issue.id] ??
      mockIssueDetail(
        id: issue.id,
        title: issue.title,
        unit: issue.unit,
        status: DetailStatus.values.byName(issue.status.name),
        urgency: DetailUrgency.values.byName(issue.priority.name),
        createdAt: issue.createdAt,
        reporterName: issue.tenantName,
      );

  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => IssueDetailsScreen(
        role: role,
        detail: detail,
        onChanged: (updated) {
          cache[issue.id] = updated;
          onStatusChanged(
            TimelineIssue(
              id: issue.id,
              title: issue.title,
              unit: issue.unit,
              tenantName: issue.tenantName,
              status: IssueStatus.values.byName(updated.status.name),
              priority: issue.priority,
              createdAt: issue.createdAt,
            ),
          );
        },
      ),
    ),
  );
}