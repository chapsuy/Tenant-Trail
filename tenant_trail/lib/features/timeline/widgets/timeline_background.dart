import 'package:material_ui/material_ui.dart';

/// Soft background from the design: sage green haze at the top,
/// cream in the middle, light peach at the bottom.
class TimelineBackground extends StatelessWidget {
  const TimelineBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFDDE7DD), // sage haze
            Color(0xFFF4F1EA), // cream
            Color(0xFFF8E8DF), // peach
          ],
          stops: [0.0, 0.3, 1.0],
        ),
      ),
      child: child,
    );
  }
}
