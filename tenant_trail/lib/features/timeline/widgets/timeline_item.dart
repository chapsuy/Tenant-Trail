import 'package:material_ui/material_ui.dart';

import '../../../backend/models/enums.dart';
import '../../../backend/models/issue.dart';
import '../../../core/theme/timeline_colors.dart';
import '../../../core/theme/timeline_styles.dart';
import '../models/timeline_role.dart';
import '../utils/timeline_format.dart';
import 'priority_chip.dart';
import 'status_chip.dart';

/// One row of the timeline: node + connecting line on the left, card on the right.
class TimelineItem extends StatelessWidget {
  const TimelineItem({
    super.key,
    required this.issue,
    required this.role,
    required this.isLast,
    this.onTap,
  });

  final Issue issue;
  final TimelineRole role;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                role == TimelineRole.landlord ? _avatarNode() : _statusNode(),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: TimelineColors.line),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _card(),
            ),
          ),
        ],
      ),
    );
  }

  // Landlord: reporter initials (until real photos are shown).
  Widget _avatarNode() => Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: issue.status.color, width: 2),
        ),
        child: CircleAvatar(
          radius: 15,
          backgroundColor: TimelineColors.primary.withAlpha(40),
          child: Text(
            initialsOf(issue.reporterName),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: TimelineColors.primaryDark,
            ),
          ),
        ),
      );

  // Tenant: filled check when resolved, ring otherwise.
  Widget _statusNode() {
    final done = issue.status == IssueStatus.resolved;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? TimelineColors.resolved : TimelineColors.background,
        border: Border.all(
          color: done ? TimelineColors.resolved : issue.status.color,
          width: 2.5,
        ),
      ),
      child: done
          ? const Icon(Icons.check, size: 18, color: Colors.white)
          : null,
    );
  }

  Widget _card() {
    final unit = issue.unitNumber;
    final meta = (unit == null || unit.isEmpty)
        ? timeAgo(issue.createdAt)
        : '${timeAgo(issue.createdAt)} • $unit';

    return Material(
      color: TimelineColors.card,
      borderRadius: BorderRadius.circular(16),
      elevation: 1.5,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      meta,
                      style: const TextStyle(
                        fontSize: 11,
                        color: TimelineColors.tertiary,
                      ),
                    ),
                  ),
                  StatusChip(issue.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                issue.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: TimelineColors.neutral,
                ),
              ),
              const SizedBox(height: 8),
              PriorityChip(issue.urgency),
            ],
          ),
        ),
      ),
    );
  }
}