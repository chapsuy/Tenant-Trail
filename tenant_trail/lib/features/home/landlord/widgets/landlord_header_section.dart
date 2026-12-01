import 'package:material_ui/material_ui.dart';

class LandlordHeaderSection extends StatelessWidget {
  final String landlordName;
  final int totalUnits;
  final int openIssues;
  final VoidCallback onAddUnitPressed;
  final VoidCallback? onProfilePressed;

  const LandlordHeaderSection({
    super.key,
    this.landlordName = 'Sarah',
    required this.totalUnits,
    required this.openIssues,
    required this.onAddUnitPressed,
    this.onProfilePressed,
  });

  static const Color _brandGreen = Color(0xFF236138);
  static const Color _issueOrange = Color(0xFFC85A28);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3ED),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Image.asset(
                      'assets/images/app_icon.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.home_work_rounded,
                        color: _brandGreen,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Tenant Trail',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: _brandGreen,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onProfilePressed,
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: const Color(0xFFE8F1EC),
                  child: Text(
                    landlordName.isNotEmpty
                        ? landlordName[0].toUpperCase()
                        : 'L',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _brandGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFEAECE9)),

        // Greeting (with subtle mint glow), KPI Stats & Add New Unit Button
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.7, -0.85),
              radius: 1.1,
              colors: [Color(0xFFE3EFE7), Color(0xFFFAF9F6)],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back!',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hello, $landlordName',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: _brandGreen,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'TOTAL UNITS',
                      value: totalUnits.toString().padLeft(2, '0'),
                      valueColor: const Color(0xFF1E293B),
                      watermarkIcon: Icons.apartment_rounded,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _StatCard(
                      label: 'OPEN ISSUES',
                      value: openIssues.toString().padLeft(2, '0'),
                      valueColor: _issueOrange,
                      watermarkIcon: Icons.warning_amber_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onAddUnitPressed,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
                  label: const Text(
                    'Add New Unit',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _brandGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final IconData watermarkIcon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.watermarkIcon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: Stack(
        children: [
          Positioned(
            right: 4,
            bottom: 2,
            child: Icon(
              watermarkIcon,
              size: 68,
              color: Colors.grey.withValues(alpha: 0.10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
