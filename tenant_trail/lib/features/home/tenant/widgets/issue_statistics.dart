import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

class IssueStatistics extends StatelessWidget {
  final int resolvedCount;
  final int openCount;

  const IssueStatistics({
    super.key,
    this.resolvedCount = 5,
    this.openCount = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatisticCard(
            count: resolvedCount.toString(),
            label: 'Resolved',
            icon: Icons.check_circle_outline_rounded,
            color: const Color(0xFF236138),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatisticCard(
            count: openCount.toString(),
            label: 'Open Issue',
            icon: Icons.error_outline_rounded,
            color: const Color(0xFF973600),
          ),
        ),
      ],
    );
  }
}

class _StatisticCard extends StatelessWidget {
  final String count;
  final String label;
  final IconData icon;
  final Color color;

  const _StatisticCard({
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 78,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      count,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                        color: Color(0xFF615E56),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}