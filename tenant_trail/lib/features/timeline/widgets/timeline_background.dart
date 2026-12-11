import 'package:material_ui/material_ui.dart';

import '../../../core/theme/timeline_colors.dart';

/// Clean Warm Alabaster canvas for the Timeline feature.
class TimelineBackground extends StatelessWidget {
  const TimelineBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: TimelineColors.background,
      child: child,
    );
  }
}
