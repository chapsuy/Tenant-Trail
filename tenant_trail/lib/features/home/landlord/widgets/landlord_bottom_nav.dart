
import 'package:material_ui/material_ui.dart';

class LandlordBottomNav extends StatelessWidget {
  final VoidCallback onHomePressed;
  final VoidCallback onTimelinePressed;
  final VoidCallback onLogIssuePressed;
  final VoidCallback onProfilePressed;

  const LandlordBottomNav({
    super.key,
    required this.onHomePressed,
    required this.onTimelinePressed,
    required this.onLogIssuePressed,
    required this.onProfilePressed,
  });

  static const Color _green = Color(0xFF236138);
  static const Color _inactive = Color(0xFF87918C);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            selected: true,
            onTap: onHomePressed,
          ),
          _NavItem(
            icon: Icons.access_time_rounded,
            label: 'Timeline',
            onTap: onTimelinePressed,
          ),
          Expanded(
            child: InkWell(
              onTap: onLogIssuePressed,
              borderRadius: BorderRadius.circular(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: _green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Log Issue',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _green,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _NavItem(
            icon: Icons.person_outline_rounded,
            label: 'Profile',
            onTap: onProfilePressed,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? LandlordBottomNav._green
        : LandlordBottomNav._inactive;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 25),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
