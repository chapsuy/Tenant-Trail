import 'package:material_ui/material_ui.dart';

import '../../backend/models/enums.dart';

/// Local colors for the issue details feature (from the design system).
/// Replace with the shared theme once it exists.
class DetailColors {
  static const primary = Color(0xFF307A4F);
  static const primaryDark = Color(0xFF0F5C3A);
  static const background = Color(0xFFF4F1EA);
  static const tertiary = Color(0xFF7A8C80);
  static const neutral = Color(0xFF2D302E);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFD6D0C4);
  static const scheduleBg = Color(0xFFE3EDE3);

  // Status
  static const reported = Color(0xFFD64545);
  static const acknowledged = Color(0xFFE0A100);
  static const inProgress = Color(0xFFB5541C);
  static const resolved = Color(0xFF307A4F);

  // Urgency
  static const low = Color(0xFF6B7280);
  static const mid = Color(0xFFE08A00);
  static const high = Color(0xFFD64545);
}

/// Colors for the shared enums, so the details screens do not need their own.
extension DetailStatusColors on IssueStatus {
  Color get detailColor => switch (this) {
        IssueStatus.reported => DetailColors.reported,
        IssueStatus.acknowledged => DetailColors.acknowledged,
        IssueStatus.scheduled => DetailColors.acknowledged,
        IssueStatus.inProgress => DetailColors.inProgress,
        IssueStatus.resolved => DetailColors.resolved,
        IssueStatus.declined => DetailColors.tertiary,
      };
}

extension DetailUrgencyColors on Urgency {
  Color get detailColor => switch (this) {
        Urgency.low => DetailColors.low,
        Urgency.mid => DetailColors.mid,
        Urgency.high => DetailColors.high,
      };
}