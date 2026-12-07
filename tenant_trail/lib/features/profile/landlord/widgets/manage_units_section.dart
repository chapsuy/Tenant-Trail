import 'package:material_ui/material_ui.dart';

enum UnitStatus { active, pending }

class ManagedUnit {
  final String id;
  final String unitAndProperty;
  final String tenantLabel;
  final UnitStatus status;

  const ManagedUnit({
    required this.id,
    required this.unitAndProperty,
    required this.tenantLabel,
    required this.status,
  });

  ManagedUnit copyWith({
    String? unitAndProperty,
    String? tenantLabel,
    UnitStatus? status,
  }) {
    return ManagedUnit(
      id: id,
      unitAndProperty: unitAndProperty ?? this.unitAndProperty,
      tenantLabel: tenantLabel ?? this.tenantLabel,
      status: status ?? this.status,
    );
  }
}

class ManageUnitsSection extends StatelessWidget {
  final List<ManagedUnit> units;
  final ValueChanged<ManagedUnit> onEditUnit;
  final ValueChanged<ManagedUnit> onRemoveUnit;
  final ValueChanged<ManagedUnit> onResendAction;

  const ManageUnitsSection({
    super.key,
    required this.units,
    required this.onEditUnit,
    required this.onRemoveUnit,
    required this.onResendAction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Manage Units',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: units.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final unit = units[index];
            return _UnitCard(
              unit: unit,
              onEdit: () => onEditUnit(unit),
              onRemove: () => onRemoveUnit(unit),
              onResend: unit.status == UnitStatus.pending
                  ? () => onResendAction(unit)
                  : null,
            );
          },
        ),
      ],
    );
  }
}

class _UnitCard extends StatelessWidget {
  final ManagedUnit unit;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final VoidCallback? onResend;

  const _UnitCard({
    required this.unit,
    required this.onEdit,
    required this.onRemove,
    required this.onResend,
  });

  static const Color _brandGreen = Color(0xFF236138);

  @override
  Widget build(BuildContext context) {
    final isPending = unit.status == UnitStatus.pending;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  unit.unitAndProperty,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isPending
                      ? const Color(0xFFFDECE4)
                      : const Color(0xFFE7F3EB),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isPending ? 'PENDING' : 'ACTIVE',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: isPending ? const Color(0xFFC85A28) : _brandGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tenant: ${unit.tenantLabel}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _UnitActionTile(
                  icon: Icons.edit_outlined,
                  label: 'Edit Unit',
                  onTap: onEdit,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _UnitActionTile(
                  icon: Icons.person_remove_outlined,
                  label: 'Remove',
                  onTap: onRemove,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _UnitActionTile(
                  icon: isPending
                      ? Icons.forward_to_inbox_rounded
                      : Icons.send_outlined,
                  label: isPending ? 'Resend Invite' : 'Resend',
                  isPrimary: isPending,
                  isDisabled: !isPending,
                  onTap: onResend,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnitActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;
  final bool isDisabled;

  const _UnitActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
    this.isDisabled = false,
  });

  static const Color _brandGreen = Color(0xFF236138);

  @override
  Widget build(BuildContext context) {
    final bgColor = isPrimary ? _brandGreen : const Color(0xFFF8F9FA);
    final iconColor = isPrimary ? Colors.white : _brandGreen;
    final labelColor = isPrimary ? Colors.white : const Color(0xFF1E293B);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
