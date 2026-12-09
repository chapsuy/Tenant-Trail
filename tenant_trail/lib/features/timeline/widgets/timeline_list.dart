import 'package:material_ui/material_ui.dart';
import '../models/timeline_issue.dart';
import '../../../core/theme/timeline_colors.dart';
import 'timeline_item.dart';

/// The scrolling list of timeline rows, with an empty state.
class TimelineList extends StatelessWidget {
  const TimelineList({
    super.key,
    required this.issues,
    required this.role,
    this.onIssueTap,
  });

  final List<TimelineIssue> issues;
  final TimelineRole role;
  final ValueChanged<TimelineIssue>? onIssueTap;

  @override
  Widget build(BuildContext context) {
    if (issues.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: TimelineColors.tertiary),
            SizedBox(height: 12),
            Text(
              'No issues found',
              style: TextStyle(color: TimelineColors.tertiary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      // Bottom padding leaves room for the floating nav bar.
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
      itemCount: issues.length,
      itemBuilder: (_, i) => TimelineItem(
        issue: issues[i],
        role: role,
        isLast: i == issues.length - 1,
        onTap: onIssueTap == null ? null : () => onIssueTap!(issues[i]),
      ),
    );
  }
}
