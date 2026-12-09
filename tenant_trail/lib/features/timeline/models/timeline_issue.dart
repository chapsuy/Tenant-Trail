import 'package:material_ui/material_ui.dart';
import '../../../core/theme/timeline_colors.dart';

enum TimelineRole { landlord, tenant }

enum IssueStatus {
  reported('Reported', TimelineColors.reported),
  acknowledged('Acknowledged', TimelineColors.acknowledged),
  inProgress('In Progress', TimelineColors.inProgress),
  resolved('Resolved', TimelineColors.resolved);

  const IssueStatus(this.label, this.color);
  final String label;
  final Color color;
}

enum IssuePriority {
  low('Low', TimelineColors.low, Icons.circle),
  mid('Mid', TimelineColors.mid, Icons.circle),
  high('High', TimelineColors.high, Icons.warning_amber_rounded);

  const IssuePriority(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;
}

/// Draft shape of an issue. Keep the field names; they become the API contract.
/// If a shared Issue model is agreed later, swap this one for it.
class TimelineIssue {
  final String id;
  final String title;
  final String unit; // e.g. "Unit 4B"
  final String tenantName;
  final IssueStatus status;
  final IssuePriority priority;
  final DateTime createdAt;

  const TimelineIssue({
    required this.id,
    required this.title,
    required this.unit,
    required this.tenantName,
    required this.status,
    required this.priority,
    required this.createdAt,
  });

  String get tenantInitials => tenantName
      .trim()
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${m[createdAt.month - 1]} ${createdAt.day}';
  }
}
