import 'package:material_ui/material_ui.dart';

import '../models/rental_property.dart';
import 'issue_form_fields.dart';
import 'issue_widgets.dart';

typedef LoadRentalProperties = Future<List<RentalProperty>> Function();
typedef PropertyUnitSelection = ({RentalProperty property, RentalUnit unit});

class PropertyUnitField extends StatelessWidget {
  const PropertyUnitField({
    super.key,
    required this.loadProperties,
    required this.value,
    required this.onChanged,
    required this.showError,
  });

  final LoadRentalProperties loadProperties;
  final PropertyUnitSelection? value;
  final ValueChanged<PropertyUnitSelection> onChanged;
  final bool showError;

  Future<void> _open(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final selection = await showModalBottomSheet<PropertyUnitSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: issueBackground,
      builder: (_) =>
          _PropertySheet(loadProperties: loadProperties, selected: value),
    );
    if (context.mounted && selection != null) onChanged(selection);
  }

  @override
  Widget build(BuildContext context) {
    final selection = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const IssueLabel('Property / Unit', required: true, compact: true),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _open(context),
          style: maintenanceSelectorStyle(showError: showError),
          child: Row(
            children: [
              const Icon(Icons.apartment_rounded, size: 20, color: issueGreen),
              const SizedBox(width: 8),
              Expanded(
                child: selection == null
                    ? const Text(
                        'Select property or unit',
                        style: TextStyle(color: issueMuted, fontSize: 14),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(selection.property.name, style: issueLabelStyle),
                          Text(
                            selection.unit.name,
                            style: const TextStyle(
                              color: issueMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 20,
                color: issueGreen,
              ),
            ],
          ),
        ),
        if (showError)
          const IssueFieldError(
            'Please select a property or unit.',
            compact: true,
          ),
      ],
    );
  }
}

class _PropertySheet extends StatefulWidget {
  const _PropertySheet({required this.loadProperties, required this.selected});

  final LoadRentalProperties loadProperties;
  final PropertyUnitSelection? selected;

  @override
  State<_PropertySheet> createState() => _PropertySheetState();
}

class _PropertySheetState extends State<_PropertySheet> {
  late Future<List<RentalProperty>> _properties;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _properties = Future.sync(widget.loadProperties);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: MediaQuery.viewInsetsOf(context).bottom > 0 ? 1 : .85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Property / Unit',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: issueText,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close property selector',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  labelText: 'Search properties or units',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<RentalProperty>>(
                future: _properties,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: issueGreen,
                        semanticsLabel: 'Loading properties',
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return _message(
                      'Couldn\'t load properties. Please try again.',
                      retry: true,
                    );
                  }
                  final properties = snapshot.requireData;
                  if (properties.isEmpty) {
                    return _message(
                      'You haven\'t registered any properties yet.',
                    );
                  }
                  final groups = [
                    for (final property in properties)
                      if (property.name.toLowerCase().contains(_query))
                        (property: property, units: property.units)
                      else if (property.units.any(
                        (unit) => unit.name.toLowerCase().contains(_query),
                      ))
                        (
                          property: property,
                          units: property.units
                              .where(
                                (unit) =>
                                    unit.name.toLowerCase().contains(_query),
                              )
                              .toList(),
                        ),
                  ];
                  if (groups.isEmpty) {
                    return _message('No properties or units found.');
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                            child: Semantics(
                              header: true,
                              child: Text(
                                group.property.name,
                                style: issueLabelStyle,
                              ),
                            ),
                          ),
                          if (group.units.isEmpty)
                            const Padding(
                              padding: EdgeInsets.fromLTRB(12, 4, 12, 12),
                              child: Text(
                                'No available units',
                                style: TextStyle(color: issueMuted),
                              ),
                            ),
                          for (final unit in group.units)
                            _unitTile(group.property, unit),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _message(String message, {bool retry = false}) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: issueText),
      ),
      if (retry)
        Center(
          child: TextButton(
            onPressed: () => setState(_load),
            child: const Text('Retry', style: TextStyle(color: issueGreen)),
          ),
        ),
    ],
  );

  Widget _unitTile(RentalProperty property, RentalUnit unit) {
    final selected =
        widget.selected?.property.id == property.id &&
        widget.selected?.unit.id == unit.id;
    return ListTile(
      title: Text(unit.name),
      selected: selected,
      selectedColor: issueGreen,
      selectedTileColor: issueSage,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      trailing: selected ? const Icon(Icons.check_rounded) : null,
      onTap: () => Navigator.pop(context, (property: property, unit: unit)),
    );
  }
}
