import 'package:material_ui/material_ui.dart';

import '../../../backend/models/issue_schedule.dart';
import '../../../core/theme/issue_details_colors.dart';
import '../utils/detail_format.dart';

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

  /// Line under the time, e.g. "Proposed by the landlord".
  final String statusText;

  /// Show the Confirm / Request reschedule buttons.
  final bool canRespond;
  final VoidCallback onConfirm;
  final VoidCallback onReschedule;

  /// Disables the buttons while an action is running.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DetailColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                'SCHEDULE',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w600,
                  color: DetailColors.tertiary,
                ),
              ),
              SizedBox(width: 6),
              Icon(Icons.info_outline, size: 14, color: DetailColors.tertiary),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DetailColors.scheduleBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    color: DetailColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fmtRange(schedule.startsAt, schedule.endsAt),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: DetailColors.neutral,
                        ),
                      ),
                      Text(
                        statusText,
                        style: const TextStyle(
                          fontSize: 11,
                          color: DetailColors.tertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (canRespond) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : onConfirm,
                    style: FilledButton.styleFrom(
                      backgroundColor: DetailColors.primaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Confirm'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : onReschedule,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DetailColors.neutral,
                      side: const BorderSide(color: DetailColors.line),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Request reschedule'),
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