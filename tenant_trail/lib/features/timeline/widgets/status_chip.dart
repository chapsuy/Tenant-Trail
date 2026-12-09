import 'package:material_ui/material_ui.dart';
import '../../../backend/models/enums.dart';
import '../../../core/theme/timeline_styles.dart';

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final IssueStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: status.color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: status.color,
        ),
      ),
    );
  }
}
