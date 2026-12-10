import 'package:material_ui/material_ui.dart';

enum UnitFilter { all, withOpenIssues, noOpenIssues }

enum TenancyStatus { occupied, pendingInvite, vacant, unknown }

class PropertyUnit {
  final String id;
  final String name;
  final String address;
  final String imagePath;
  final int? tenantCount;
  final int openIssues;
  final TenancyStatus tenancyStatus;

  const PropertyUnit({
    required this.id,
    required this.name,
    required this.address,
    required this.imagePath,
    required this.tenantCount,
    required this.openIssues,
    this.tenancyStatus = TenancyStatus.unknown,
  });
}

class MyUnitsSection extends StatelessWidget {
  final List<PropertyUnit> units;
  final VoidCallback onFilterPressed;
  final ValueChanged<PropertyUnit> onUnitPressed;
  final bool isFiltered;

  const MyUnitsSection({
    super.key,
    required this.units,
    required this.onFilterPressed,
    required this.onUnitPressed,
    this.isFiltered = false,
  });

  static const Color _darkText = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Units',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            IconButton(
              onPressed: onFilterPressed,
              icon: Icon(
                Icons.filter_list_rounded,
                color: isFiltered
                    ? const Color(0xFF236138)
                    : _darkText,
                size: 22,
              ),
              tooltip: 'Filter units',
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (units.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                isFiltered
                    ? 'No units match the selected filter.'
                    : 'No units added yet.',
                style: const TextStyle(
                  fontSize: 14,
                  color: _darkText,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 266,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: units.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final unit = units[index];

                return _UnitCard(
                  unit: unit,
                  onTap: () => onUnitPressed(unit),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _UnitCard extends StatelessWidget {
  final PropertyUnit unit;
  final VoidCallback onTap;

  const _UnitCard({
    required this.unit,
    required this.onTap,
  });

  static const Color _darkText = Color(0xFF1E293B);
  static const Color _brandGreen = Color(0xFF236138);
  static const Color _issueOrange = Color(0xFFC85A28);

  String get _tenancyLabel {
    switch (unit.tenancyStatus) {
      case TenancyStatus.occupied:
        return 'Occupied';
      case TenancyStatus.pendingInvite:
        return 'Pending Invite';
      case TenancyStatus.vacant:
        return 'Vacant';
      case TenancyStatus.unknown:
        return 'Status unavailable';
    }
  }

  Color get _tenancyColor {
    switch (unit.tenancyStatus) {
      case TenancyStatus.occupied:
        return _brandGreen;
      case TenancyStatus.pendingInvite:
        return _issueOrange;
      case TenancyStatus.vacant:
      case TenancyStatus.unknown:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                unit.imagePath,
                width: 220,
                height: 130,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) {
                  return Container(
                    width: 220,
                    height: 130,
                    color: const Color(0xFFE8F1EC),
                    child: const Icon(
                      Icons.apartment_rounded,
                      size: 50,
                      color: _brandGreen,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            Text(
              unit.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              unit.address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                const Icon(
                  Icons.people_alt_outlined,
                  size: 16,
                  color: _brandGreen,
                ),
                const SizedBox(width: 4),
                Text(
                  unit.tenantCount?.toString() ?? '—',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _darkText,
                  ),
                ),

                const Spacer(),

                if (unit.openIssues > 0) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: _issueOrange,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    unit.openIssues == 1
                        ? '1 Open Issue'
                        : '${unit.openIssues} Open Issues',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _issueOrange,
                    ),
                  ),
                ] else
                  const Text(
                    'No Open Issues',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _brandGreen,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              _tenancyLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _tenancyColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}