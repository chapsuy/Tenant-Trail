import 'package:material_ui/material_ui.dart';

import 'widgets/landlord_header_section.dart';
import 'widgets/pending_requests_section.dart';

class LandlordHomeScreen extends StatefulWidget {
  const LandlordHomeScreen({super.key});

  @override
  State<LandlordHomeScreen> createState() => _LandlordHomeScreenState();
}

class _LandlordHomeScreenState extends State<LandlordHomeScreen> {
  final int _totalUnits = 12;
  int _openIssues = 4;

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
                onAddUnitPressed: () {},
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
            ],
          ),
        ),
      ),
    );
  }
}
