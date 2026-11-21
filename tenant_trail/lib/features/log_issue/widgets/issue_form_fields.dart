import 'package:material_ui/material_ui.dart';

import 'issue_widgets.dart';

const _categoryOptions = [
  'Plumbing',
  'Electrical',
  'Structural Damage',
  'Appliances',
  'Water Leakage',
  'Pest Control',
  'Cleaning and Sanitation',
  'Other',
];

class IssueCategoryField extends StatefulWidget {
  const IssueCategoryField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.showError,
  });

  final String? value;
  final ValueChanged<String> onChanged;
  final bool showError;

  @override
  State<IssueCategoryField> createState() => _IssueCategoryFieldState();
}

class _IssueCategoryFieldState extends State<IssueCategoryField> {
  bool _open = false;

  void _close() {
    if (_open) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) => TapRegion(
    onTapOutside: (_) => _close(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const IssueLabel('Category', required: true),
        const SizedBox(height: 8),
        Semantics(
          expanded: _open,
          child: OutlinedButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              setState(() => _open = !_open);
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: widget.value == null ? issueMuted : issueText,
              side: BorderSide(
                color: widget.showError ? issueError : issueBorder,
              ),
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.value ?? 'Select a category',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                Icon(
                  _open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: issueGreen,
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.topCenter,
          curve: Curves.easeOutCubic,
          child: _open
              ? Material(
                  color: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    side: BorderSide(color: issueBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: SingleChildScrollView(
                      primary: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final option in _categoryOptions)
                            _categoryOption(option),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (widget.showError) const _FieldError('Please select a category.'),
      ],
    ),
  );

  Widget _categoryOption(String option) {
    final selected = widget.value == option;
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: () {
          _close();
          widget.onChanged(option);
        },
        style: TextButton.styleFrom(
          backgroundColor: selected ? issueSage : Colors.white,
          foregroundColor: issueText,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: const RoundedRectangleBorder(),
        ),
        child: Row(
          children: [
            Expanded(child: Text(option, style: const TextStyle(fontSize: 16))),
            if (selected) const Icon(Icons.check, color: issueGreen),
          ],
        ),
      ),
    );
  }
}

enum IssueUrgencyChoice {
  low('Low', Icons.arrow_downward),
  mid('Mid', Icons.remove),
  high('High', Icons.warning_amber_rounded);

  const IssueUrgencyChoice(this.label, this.icon);

  final String label;
  final IconData icon;
}

class IssueUrgencyField extends StatelessWidget {
  const IssueUrgencyField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.showError,
  });

  final IssueUrgencyChoice? value;
  final ValueChanged<IssueUrgencyChoice> onChanged;
  final bool showError;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const IssueLabel('Urgency', required: true),
      const SizedBox(height: 8),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final choice in IssueUrgencyChoice.values) ...[
              if (choice != IssueUrgencyChoice.low) const SizedBox(width: 8),
              Expanded(
                child: _UrgencyOption(
                  choice: choice,
                  selected: value == choice,
                  onPressed: () => onChanged(choice),
                ),
              ),
            ],
          ],
        ),
      ),
      if (showError) const _FieldError('Please choose an urgency level.'),
    ],
  );
}

class _UrgencyOption extends StatelessWidget {
  const _UrgencyOption({
    required this.choice,
    required this.selected,
    required this.onPressed,
  });

  final IssueUrgencyChoice choice;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final high = selected && choice == IssueUrgencyChoice.high;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: high
              ? issueError
              : selected
              ? issueSage
              : Colors.white,
          foregroundColor: high
              ? Colors.white
              : selected
              ? issueGreen
              : issueMuted,
          side: BorderSide(
            color: high
                ? issueError
                : selected
                ? issueGreen
                : issueBorder,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          minimumSize: const Size(0, 64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(choice.icon, size: 20),
            const SizedBox(height: 4),
            Text(
              choice.label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class IssueDescriptionField extends StatelessWidget {
  const IssueDescriptionField({
    super.key,
    required this.controller,
    required this.validate,
    required this.onSaveDraft,
  });

  static const maxLength = 300;
  static const minLength = 10;

  final TextEditingController controller;
  final bool validate;
  final VoidCallback onSaveDraft;

  static String? errorFor(String value) =>
      value.trim().characters.length < minLength
      ? 'Describe the issue in at least $minLength characters.'
      : null;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Expanded(
            child: IssueLabel('What is the problem?', required: true),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: onSaveDraft,
                icon: const Icon(Icons.bookmark_border, size: 18),
                label: const Text('Save Draft'),
                style: TextButton.styleFrom(
                  foregroundColor: issueGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      TextFormField(
        controller: controller,
        autovalidateMode: validate
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        validator: (value) => errorFor(value ?? ''),
        buildCounter:
            (
              context, {
              required currentLength,
              required isFocused,
              required maxLength,
            }) => Text(
              '$currentLength / $maxLength',
              style: const TextStyle(color: issueMuted, fontSize: 14),
            ),
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(color: issueText, fontSize: 16),
        minLines: 4,
        maxLines: 6,
        maxLength: maxLength,
        decoration: InputDecoration(
          hintText: 'Describe the issue in detail',
          hintStyle: const TextStyle(color: issueMuted),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: _border(issueBorder),
          focusedBorder: _border(issueGreen),
          errorBorder: _border(issueError),
          focusedErrorBorder: _border(issueError),
          errorStyle: const TextStyle(color: issueError),
          errorMaxLines: 3,
        ),
      ),
    ],
  );

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
}

class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      message,
      style: const TextStyle(color: issueError, fontSize: 14),
    ),
  );
}
