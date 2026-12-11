import 'package:material_ui/material_ui.dart';

import '../../../backend/models/enums.dart';
import '../../../backend/models/issue_schedule.dart';
import '../../../core/theme/issue_details_colors.dart';
import '../utils/detail_format.dart';

/// Tactile appointment ticket with a mini calendar date block.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.schedule,
    required this.statusText,
    required this.canRespond,
    required this.onConfirm,
    required this.onReschedule,
    this.busy = false,
  });

  final IssueSchedule schedule;
  final String statusText;
  final bool canRespond;
  final VoidCallback onConfirm;
  final VoidCallback onReschedule;
  final bool busy;

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  @override
  Widget build(BuildContext context) {
    final local = schedule.startsAt.toLocal();
    final month = _months[local.month - 1];
    final day = '${local.day}';
    final timeRange =
        '${fmtTime(schedule.startsAt)} – ${fmtTime(schedule.endsAt)}';
    final isConfirmed = schedule.status == ScheduleStatus.confirmed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isConfirmed
            ? DetailColors.primarySoft
            : DetailColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Mini calendar date block
              Container(
                width: 54,
                height: 58,
                decoration: BoxDecoration(
                  color: DetailColors.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      month,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: isConfirmed
                            ? DetailColors.primary
                            : DetailColors.scheduled,
                      ),
                    ),
                    Text(
                      day,
                      style: const TextStyle(
                        fontSize: 21,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: DetailColors.neutral,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeRange,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: DetailColors.neutral,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusText,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.38,
                        color: DetailColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (canRespond) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : onConfirm,
                    style: FilledButton.styleFrom(
                      backgroundColor: DetailColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Confirm visit'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton(
                    onPressed: busy ? null : onReschedule,
                    style: TextButton.styleFrom(
                      foregroundColor: DetailColors.neutral,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Ask another time'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
