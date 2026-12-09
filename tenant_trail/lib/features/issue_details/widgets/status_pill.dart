import 'package:material_ui/material_ui.dart';
import '../models/issue_detail.dart';

/// The "● ACKNOWLEDGED" label. This is the label that changes with the status.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key, this.onPhoto = false});

  final DetailStatus status;
  final bool onPhoto; // lighter background when shown over the hero photo

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color:
            onPhoto ? Colors.white.withAlpha(215) : status.color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration:
                BoxDecoration(color: status.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}
