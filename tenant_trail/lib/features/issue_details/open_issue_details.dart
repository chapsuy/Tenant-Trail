import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/models/enums.dart';
import '../timeline/state/timeline_controller.dart';
import 'issue_details_screen.dart';

/// Opens Issue Details for a timeline card, then reloads the timeline so it
/// shows any status change made on the details screen.
Future<void> openIssueDetails({
  required BuildContext context,
  required String issueId,
  required UserRole role,
}) async {
  // Read before the await, so the context is not used after the screen closes.
  final container = ProviderScope.containerOf(context, listen: false);

  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => IssueDetailsScreen(issueId: issueId, role: role),
    ),
  );

  container.read(timelineControllerProvider.notifier).refresh();
}