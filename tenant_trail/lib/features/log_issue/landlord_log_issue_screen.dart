import 'package:material_ui/material_ui.dart';

import 'models/rental_property.dart';
import 'models/repair_issue.dart';
import 'widgets/log_issue_form.dart';
import 'widgets/property_unit_field.dart';

class LandlordLogIssueScreen extends StatefulWidget {
  const LandlordLogIssueScreen({
    super.key,
    required this.loadProperties,
    this.saveDraft,
    this.postIssue,
    this.initialDraft,
    this.recoverLostEvidence = true,
  });

  final LoadRentalProperties loadProperties;
  final Future<void> Function(RepairIssueDraft)? saveDraft;
  final Future<void> Function(RepairIssue)? postIssue;

  /// A saved draft supplied by the caller when opening a new form instance.
  final RepairIssueDraft? initialDraft;
  final bool recoverLostEvidence;

  @override
  State<LandlordLogIssueScreen> createState() => _LandlordLogIssueScreenState();
}

class _LandlordLogIssueScreenState extends State<LandlordLogIssueScreen> {
  PropertyUnitSelection? _location;
  bool _useDraftLocation = true;

  @override
  void initState() {
    super.initState();
    final propertyId = widget.initialDraft?.propertyId;
    final unitId = widget.initialDraft?.unitId;
    if (propertyId != null && unitId != null) {
      _restoreLocation(propertyId, unitId);
    }
  }

  Future<void> _restoreLocation(String propertyId, String unitId) async {
    try {
      final properties = await widget.loadProperties();
      if (!mounted || !_useDraftLocation) return;
      for (final property in properties.where(
        (item) => item.id == propertyId,
      )) {
        for (final unit in property.units.where((item) => item.id == unitId)) {
          setState(() => _location = (property: property, unit: unit));
          return;
        }
      }
    } catch (_) {
      // The selector can retry loading properties without losing the draft.
    }
  }

  RentalLocationIds? get _draftLocation {
    if (!_useDraftLocation) return null;
    final propertyId = widget.initialDraft?.propertyId;
    final unitId = widget.initialDraft?.unitId;
    return propertyId == null || unitId == null
        ? null
        : (propertyId: propertyId, unitId: unitId);
  }

  @override
  Widget build(BuildContext context) {
    final selection = _location;
    final location = selection == null
        ? null
        : (propertyId: selection.property.id, unitId: selection.unit.id);
    return LogIssueForm(
      initialDraft: widget.initialDraft,
      saveDraft: widget.saveDraft,
      postIssue: widget.postIssue,
      location: location,
      draftLocation: location ?? _draftLocation,
      recoverLostEvidence: widget.recoverLostEvidence,
      locationFieldBuilder: (showError) => PropertyUnitField(
        loadProperties: widget.loadProperties,
        value: selection,
        showError: showError,
        onChanged: (value) => setState(() {
          _useDraftLocation = false;
          _location = value;
        }),
      ),
      onPosted: () => setState(() {
        _useDraftLocation = false;
        _location = null;
      }),
    );
  }
}
