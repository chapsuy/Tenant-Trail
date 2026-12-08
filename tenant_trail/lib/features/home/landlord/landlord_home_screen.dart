import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../backend/models/issue.dart';
import 'landlord_home_provider.dart';
import 'widgets/landlord_header_section.dart';
import 'widgets/pending_requests_section.dart';
import 'widgets/my_units_section.dart';
import '../../units/add_new_unit_screen.dart';

class LandlordHomeScreen extends ConsumerWidget {
  const LandlordHomeScreen({super.key, this.onProfilePressed});

  final VoidCallback? onProfilePressed;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(landlordHomeProvider);

    try {
      await ref.read(landlordHomeProvider.future);
    } catch (_) {
      // The provider's error state is displayed by the homepage.
    }
  }

  Future<void> _openAddUnit(BuildContext context, WidgetRef ref) async {
    final result = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AddNewUnitScreen()));

    if (!context.mounted) return;

    if (result == true) {
      ref.invalidate(landlordHomeProvider);
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    return parts
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  MaintenanceRequest _toMaintenanceRequest(Issue issue, LandlordHomeData data) {
    final unit = data.units.firstWhere((unit) => unit.id == issue.unitId);

    final reporterName = issue.reporterName?.trim();

    final tenantName = reporterName == null || reporterName.isEmpty
        ? 'Tenant'
        : reporterName;

    final nickname = unit.nickname?.trim();

    final unitAndProperty = nickname == null || nickname.isEmpty
        ? unit.unitNumber
        : '${unit.unitNumber} • $nickname';

    return MaintenanceRequest(
      id: issue.id,
      tenantName: tenantName,
      unitAndProperty: unitAndProperty,
      priority: issue.urgency.label,
      title: issue.title,
      description: issue.description,
      avatarInitials: _getInitials(tenantName),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeData = ref.watch(landlordHomeProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF236138),
          onRefresh: () => _refresh(ref),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 28),
            child: homeData.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 100),
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF236138)),
                ),
              ),
              error: (error, stackTrace) => Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 40,
                      color: Color(0xFF236138),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load your homepage.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        ref.invalidate(landlordHomeProvider);
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
              data: (data) => _buildHomeContent(context, ref, data),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeContent(
    BuildContext context,
    WidgetRef ref,
    LandlordHomeData data,
  ) {
    final units = data.units.map((unit) {
      final nickname = unit.nickname?.trim();

      return PropertyUnit(
        id: unit.id,
        name: nickname == null || nickname.isEmpty
            ? unit.unitNumber
            : '${unit.unitNumber} - $nickname',
        address: unit.address,
        imagePath: 'assets/images/placeholder_residence.jpg',
        tenantCount: null,
        openIssues: data.openIssuesByUnit[unit.id] ?? 0,
      );
    }).toList();

    final pendingRequests = data.pendingRequests
        .map((issue) => _toMaintenanceRequest(issue, data))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LandlordHeaderSection(
          landlordName: data.landlordName,
          totalUnits: data.totalUnits,
          openIssues: data.openIssues,
          onAddUnitPressed: () => _openAddUnit(context, ref),
          onProfilePressed: onProfilePressed ?? () {},
        ),
        const SizedBox(height: 26),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: PendingRequestsSection(
            requests: pendingRequests,
            onViewAllPressed: () {
              _showMessage(
                context,
                'All pending requests are displayed below.',
              );
            },
            onApprove: (request) {
              _showMessage(context, 'Request approval is not available yet.');
            },
            onDecline: (request) {
              _showMessage(context, 'Request decline is not available yet.');
            },
          ),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: MyUnitsSection(
            units: units,
            onFilterPressed: () {
              _showMessage(context, 'Unit filtering is coming soon.');
            },
            onUnitPressed: (unit) {
              _showMessage(context, '${unit.name} details are coming soon.');
            },
          ),
        ),
      ],
    );
  }
}
