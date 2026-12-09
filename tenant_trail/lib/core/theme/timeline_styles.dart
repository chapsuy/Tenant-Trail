import 'package:material_ui/material_ui.dart';

import '../../backend/models/enums.dart';
import 'timeline_colors.dart';

/// Colors and icons for the shared [IssueStatus] and [Urgency] enums, so the
/// timeline no longer needs its own copies of them.
extension TimelineIssueStatusStyle on IssueStatus {
  Color get color => switch (this) {
        IssueStatus.reported => TimelineColors.reported,
        IssueStatus.acknowledged => TimelineColors.acknowledged,
        IssueStatus.scheduled => TimelineColors.acknowledged,
        IssueStatus.inProgress => TimelineColors.inProgress,
        IssueStatus.resolved => TimelineColors.resolved,
        IssueStatus.declined => TimelineColors.tertiary,
      };
}

extension TimelineUrgencyStyle on Urgency {
  Color get color => switch (this) {
        Urgency.low => TimelineColors.low,
        Urgency.mid => TimelineColors.mid,
        Urgency.high => TimelineColors.high,
      };

  IconData get icon =>
      this == Urgency.high ? Icons.warning_amber_rounded : Icons.circle;
}
