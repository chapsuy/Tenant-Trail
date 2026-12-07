import 'package:material_ui/material_ui.dart';
import '../models/timeline_issue.dart';

class PriorityChip extends StatelessWidget {
  const PriorityChip(this.priority, {super.key});
  final IssuePriority priority;

  @override
  Widget build(BuildContext context) {
    final isHigh = priority == IssuePriority.high;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: priority.color.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(priority.icon, size: isHigh ? 11 : 6, color: priority.color),
          const SizedBox(width: 4),
          Text(
            priority.label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: priority.color,
            ),
          ),
        ],
      ),
    );
  }
}
