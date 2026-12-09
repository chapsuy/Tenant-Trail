import 'package:material_ui/material_ui.dart';

import '../../backend/models/enums.dart';
import '../../backend/models/issue.dart';
import 'data/mock_issue_details.dart';
import 'issue_details_screen.dart';
import 'models/issue_detail.dart';

/// Opens Issue Details for a timeline card.
///
/// TEMPORARY BRIDGE: the screen still builds its content from
/// mock_issue_details.dart. Step 8 replaces this with
/// IssueDetailRepository.getIssueDetail(issue.id), and then [cache] goes away.
///
/// [cache] keeps the edited details (notes, schedule, status) for the session,
/// so reopening an issue shows what was changed.
Future<void> openIssueDetails({
  required BuildContext context,
  required Issue issue,
  required DetailRole role,
  required Map<String, IssueDetail> cache,
}) {
  final detail = cache[issue.id] ??
      mockIssueDetail(
        id: issue.id,
        title: issue.title,
        unit: issue.unitNumber ?? '',
        status: _detailStatus(issue.status),
        urgency: DetailUrgency.values.byName(issue.urgency.name),
        createdAt: issue.createdAt,
        reporterName: issue.reporterName ?? 'Tenant',
      );

  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => IssueDetailsScreen(
        role: role,
        detail: detail,
        onChanged: (updated) => cache[issue.id] = updated,
      ),
    ),
  );
}

/// The old screen only knows four statuses. Scheduled and declined do not
/// exist there, so they show as the nearest one until step 8.
DetailStatus _detailStatus(IssueStatus status) => switch (status) {
      IssueStatus.reported => DetailStatus.reported,
      IssueStatus.acknowledged => DetailStatus.acknowledged,
      IssueStatus.scheduled => DetailStatus.acknowledged,
      IssueStatus.inProgress => DetailStatus.inProgress,
      IssueStatus.resolved => DetailStatus.resolved,
      IssueStatus.declined => DetailStatus.reported,
    };