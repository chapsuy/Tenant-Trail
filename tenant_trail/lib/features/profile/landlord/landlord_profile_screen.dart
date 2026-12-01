import 'package:material_ui/material_ui.dart';

import 'widgets/manage_units_section.dart';
import 'widgets/profile_header_card.dart';

class LandlordProfileScreen extends StatefulWidget {
  const LandlordProfileScreen({super.key, this.onLogout});

final VoidCallback? onLogout;

  @override
  State<LandlordProfileScreen> createState() => _LandlordProfileScreenState();
}

class _LandlordProfileScreenState extends State<LandlordProfileScreen> {
  static const Color _brandGreen = Color(0xFF236138);

  bool _pushNotifications = true;
  bool _emailSummary = false;

  final List<ManagedUnit> _units = [
    const ManagedUnit(
      id: '1',
      unitAndProperty: 'Unit 402 - Maple Heights',
      tenantLabel: 'Alex Rivera',
      status: UnitStatus.active,
    ),
    const ManagedUnit(
      id: '2',
      unitAndProperty: 'Unit 105 - Sunnyside Apts',
      tenantLabel: 'Pending Invite',
      status: UnitStatus.pending,
    ),
  ];

  void _openEditUnitSheet(ManagedUnit unit) {
    final unitController = TextEditingController(text: unit.unitAndProperty);
    final tenantController = TextEditingController(text: unit.tenantLabel);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Unit',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: unitController,
                decoration: InputDecoration(
                  labelText: 'Unit & Property Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tenantController,
                decoration: InputDecoration(
                  labelText: 'Tenant Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final updatedUnit = unitController.text.trim();
                    final updatedTenant = tenantController.text.trim();
                    if (updatedUnit.isNotEmpty) {
                      setState(() {
                        final idx = _units.indexWhere((u) => u.id == unit.id);
                        if (idx != -1) {
                          _units[idx] = _units[idx].copyWith(
                            unitAndProperty: updatedUnit,
                            tenantLabel: updatedTenant.isEmpty
                                ? 'Pending Invite'
                                : updatedTenant,
                          );
                        }
                      });
                    }
                    Navigator.pop(sheetContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _brandGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleRemoveUnit(ManagedUnit unit) {
    setState(() {
      _units.removeWhere((u) => u.id == unit.id);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Removed ${unit.unitAndProperty}')));
  }

  void _handleResendAction(ManagedUnit unit) {
    final msg = unit.status == UnitStatus.pending
        ? 'Invite resent for ${unit.unitAndProperty}!'
        : '${unit.tenantLabel} is already active.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      body: Stack(
        children: [
          Positioned(
            top: -60,
            left: -80,
            child: Container(
              width: 440,
              height: 440,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFC5E1D0).withValues(alpha: 0.85),
                    const Color(0xFFDCECE2).withValues(alpha: 0.45),
                    const Color(0xFFFAF9F6).withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: 340,
            right: -110,
            child: Container(
              width: 460,
              height: 460,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFF0C7B3).withValues(alpha: 0.85),
                    const Color(0xFFF6DFD3).withValues(alpha: 0.45),
                    const Color(0xFFFAF9F6).withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: -100,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFCFE4D7).withValues(alpha: 0.7),
                    const Color(0xFFFAF9F6).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: Colors.white.withValues(alpha: 0.85),
                    padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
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
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Tenant Trail',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: _brandGreen,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFEAECE9),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ProfileHeaderCard(),
                        const SizedBox(height: 22),
                        ManageUnitsSection(
                          units: _units,
                          onEditUnit: _openEditUnitSheet,
                          onRemoveUnit: _handleRemoveUnit,
                          onResendAction: _handleResendAction,
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Notification Settings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.86),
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
                            children: [
                              _NotificationTile(
                                icon: Icons.notifications_none_rounded,
                                title: 'Push Notifications',
                                subtitle: 'Maintenance alerts & messages',
                                value: _pushNotifications,
                                onChanged: (val) =>
                                    setState(() => _pushNotifications = val),
                              ),
                              const Divider(
                                height: 1,
                                indent: 56,
                                color: Color(0xFFF1F5F9),
                              ),
                              _NotificationTile(
                                icon: Icons.mail_outline_rounded,
                                title: 'Email Summary',
                                subtitle: 'Weekly performance reports',
                                value: _emailSummary,
                                onChanged: (val) =>
                                    setState(() => _emailSummary = val),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: TextButton.icon(
                            onPressed: widget.onLogout,
                            icon: const Icon(
                              Icons.logout_rounded,
                              color: Color(0xFFD9532F),
                              size: 20,
                            ),
                            label: const Text(
                              'Logout',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFD9532F),
                              ),
                            ),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFF9ECE9),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            'Tenant Trail v2.4.0 • Secured with GlassGuard',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  static const Color _brandGreen = Color(0xFF236138);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF334155), size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: _brandGreen,
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
