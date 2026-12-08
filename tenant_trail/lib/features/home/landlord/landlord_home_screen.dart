import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../backend/models/issue.dart';
import 'landlord_home_provider.dart';
import 'widgets/landlord_header_section.dart';
import 'widgets/pending_requests_section.dart';
import 'widgets/my_units_section.dart';
import '../../units/add_new_unit_screen.dart';

class LandlordHomeScreen extends ConsumerStatefulWidget {
  const LandlordHomeScreen({super.key, this.onProfilePressed});

  final VoidCallback? onProfilePressed;

  @override
  ConsumerState<LandlordHomeScreen> createState() => _LandlordHomeScreenState();
}

class _LandlordHomeScreenState extends ConsumerState<LandlordHomeScreen> {
  UnitFilter _selectedFilter = UnitFilter.all;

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

  Future<void> _showUnitFilter(BuildContext context) async {
    final selected = await showModalBottomSheet<UnitFilter>(
      context: context,
      backgroundColor: const Color(0xFFFAF9F6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter Units',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 12),
                _buildFilterOption(sheetContext, UnitFilter.all, 'All Units'),
                _buildFilterOption(
                  sheetContext,
                  UnitFilter.withOpenIssues,
                  'With Open Issues',
                ),
                _buildFilterOption(
                  sheetContext,
                  UnitFilter.noOpenIssues,
                  'No Open Issues',
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selected == null) return;

    setState(() {
      _selectedFilter = selected;
    });
  }

  Widget _buildFilterOption(
    BuildContext context,
    UnitFilter filter,
    String label,
  ) {
    final isSelected = _selectedFilter == filter;

    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? const Color(0xFF236138) : const Color(0xFF1E293B),
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF236138))
          : null,
      onTap: () => Navigator.of(context).pop(filter),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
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

    final filteredUnits = units.where((unit) {
      switch (_selectedFilter) {
        case UnitFilter.all:
          return true;
        case UnitFilter.withOpenIssues:
          return unit.openIssues > 0;
        case UnitFilter.noOpenIssues:
          return unit.openIssues == 0;
      }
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
          onProfilePressed: widget.onProfilePressed ?? () {},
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
            units: filteredUnits,
            isFiltered: _selectedFilter != UnitFilter.all,
            onFilterPressed: () => _showUnitFilter(context),
            onUnitPressed: (unit) {
              _showMessage(context, '${unit.name} details are coming soon.');
            },
          ),
        ),
      ],
    );
  }
}
