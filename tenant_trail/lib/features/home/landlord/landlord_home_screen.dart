import 'package:material_ui/material_ui.dart';

import 'widgets/landlord_header_section.dart';
import 'widgets/pending_requests_section.dart';
import 'widgets/my_units_section.dart';
import 'widgets/landlord_bottom_nav.dart';
import '../../units/add_new_unit_screen.dart';

class LandlordHomeScreen extends StatefulWidget {
  const LandlordHomeScreen({super.key});

  @override
  State<LandlordHomeScreen> createState() => _LandlordHomeScreenState();
}

class _LandlordHomeScreenState extends State<LandlordHomeScreen> {
  final int _totalUnits = 12;
  int _openIssues = 4;

  final List<PropertyUnit> _units = [
    const PropertyUnit(
      id: '1',
      name: 'Sunset Heights',
      address: '1042 Maple Ave, Downtown',
      imagePath: 'assets/images/sunset_heights.png',
      tenantCount: 5,
      openIssues: 2,
    ),
    const PropertyUnit(
      id: '2',
      name: 'Green Valley Estates',
      address: '88 Pine Rd, Hillside',
      imagePath: 'assets/images/green_valley.png',
      tenantCount: 1,
      openIssues: 0,
    ),
  ];

  final List<MaintenanceRequest> _pendingRequests = [
    const MaintenanceRequest(
      id: '1',
      tenantName: 'Jordan Smith',
      unitAndProperty: 'Unit 4B • Sunset Heights',
      priority: 'High',
      title: 'Leaking kitchen faucet',
      description: 'Water is pooling under the sink cabinet and dripping...',
      avatarInitials: 'JS',
    ),
    const MaintenanceRequest(
      id: '2',
      tenantName: 'Sarah Jenkins',
      unitAndProperty: 'Unit 12A • Green Valley Estates',
      priority: 'High',
      title: 'Loose door handle',
      description: 'The handle on the main entrance door feels shaky...',
      avatarInitials: 'SJ',
    ),
  ];

  void _handleApprove(MaintenanceRequest request) {
    setState(() {
      _pendingRequests.removeWhere((item) => item.id == request.id);
      if (_openIssues > 0) _openIssues--;
    });
  }

  void _handleDecline(MaintenanceRequest request) {
    setState(() {
      _pendingRequests.removeWhere((item) => item.id == request.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LandlordHeaderSection(
                landlordName: 'Sarah',
                totalUnits: _totalUnits,
                openIssues: _openIssues,
                onAddUnitPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AddNewUnitScreen(),
                    ),
                  );
                },
                onProfilePressed: () {},
              ),
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: PendingRequestsSection(
                  requests: _pendingRequests,
                  onViewAllPressed: () {},
                  onApprove: _handleApprove,
                  onDecline: _handleDecline,
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: MyUnitsSection(
                  units: _units,
                  onFilterPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Unit filtering is coming soon.'),
                      ),
                    );
                  },
                  onUnitPressed: (unit) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${unit.name} details are coming soon.'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: LandlordBottomNav(
          onHomePressed: () {},
          onTimelinePressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Timeline is coming soon.'),
              ),
            );
          },
          onLogIssuePressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Log Issue is coming soon.'),
              ),
            );
          },
          onProfilePressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Profile is coming soon.'),
              ),
            );
          },
        ),
      ),
    );
  }
}