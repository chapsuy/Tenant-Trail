import 'package:material_ui/material_ui.dart';
import '../models/issue_detail.dart';
import '../../../core/theme/issue_details_colors.dart';

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.schedule,
    required this.canRespond,
    required this.onConfirm,
    required this.onReschedule,
  });

  final IssueSchedule schedule;

  /// Show the Confirm / Request reschedule buttons.
  final bool canRespond;
  final VoidCallback onConfirm;
  final VoidCallback onReschedule;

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
                        fmtRange(schedule.start, schedule.end),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: DetailColors.neutral,
                        ),
                      ),
                      Text(
                        schedule.confirmed
                            ? 'Confirmed by Tenant'
                            : 'Proposed by ${schedule.proposedBy}',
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
          if (canRespond && !schedule.confirmed) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onConfirm,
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
                    onPressed: onReschedule,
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
