import 'package:flutter/services.dart' show MaxLengthEnforcement;
import 'package:material_ui/material_ui.dart';

import '../models/repair_issue.dart';
import 'issue_widgets.dart';

export '../models/repair_issue.dart' show IssueUrgencyChoice;

const _categoryOptions = [
  'Plumbing',
  'Electrical',
  'Structural Damage',
  'Appliances',
  'Water Leakage',
  'Pest Control',
  'Cleaning and Sanitation',
];

class IssueCategoryField extends StatefulWidget {
  const IssueCategoryField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.showError,
    this.compact = false,
    this.otherLabel = 'Other',
  });

  final String? value;
  final ValueChanged<String> onChanged;
  final bool showError;
  final bool compact;
  final String otherLabel;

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
        IssueLabel('Category', required: true, compact: widget.compact),
        const SizedBox(height: 8),
        Semantics(
          expanded: _open,
          child: OutlinedButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              setState(() => _open = !_open);
            },
            style: widget.compact
                ? maintenanceSelectorStyle(showError: widget.showError)
                : OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: widget.value == null
                        ? issueMuted
                        : issueText,
                    side: BorderSide(
                      color: widget.showError ? issueError : _borderColor,
                    ),
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.value ?? 'Select a category',
                    style: TextStyle(
                      color: widget.compact && widget.value == null
                          ? issueMuted
                          : null,
                      fontSize: widget.value == null
                          ? (widget.compact ? 14 : 15)
                          : 16,
                    ),
                  ),
                ),
                Icon(
                  _open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: widget.compact ? 20 : null,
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
                  shape: RoundedRectangleBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                    side: BorderSide(color: _borderColor),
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
                          _categoryOption(widget.otherLabel),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (widget.showError)
          IssueFieldError('Please select a category.', compact: widget.compact),
      ],
    ),
  );

  Color get _borderColor =>
      widget.compact ? maintenanceFieldBorder : issueBorder;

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

extension on IssueUrgencyChoice {
  String get label => switch (this) {
    IssueUrgencyChoice.low => 'Low',
    IssueUrgencyChoice.mid => 'Mid',
    IssueUrgencyChoice.high => 'High',
  };

  IconData get icon => switch (this) {
    IssueUrgencyChoice.low => Icons.keyboard_double_arrow_down_rounded,
    IssueUrgencyChoice.mid => Icons.error_outline_rounded,
    IssueUrgencyChoice.high => Icons.warning_amber_rounded,
  };

  Color get color => switch (this) {
    IssueUrgencyChoice.low => issueGreen,
    IssueUrgencyChoice.mid => const Color(0xFF925C17),
    IssueUrgencyChoice.high => issueError,
  };

  Color get tint => switch (this) {
    IssueUrgencyChoice.low => const Color(0xFFE9F1E8),
    IssueUrgencyChoice.mid => const Color(0xFFFFF4DD),
    IssueUrgencyChoice.high => issueErrorBackground,
  };
}

class IssueUrgencyField extends StatelessWidget {
  const IssueUrgencyField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.showError,
    this.horizontal = false,
  });

  final IssueUrgencyChoice? value;
  final ValueChanged<IssueUrgencyChoice> onChanged;
  final bool showError;
  final bool horizontal;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      IssueLabel('Urgency', required: true, compact: horizontal),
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
                  horizontal: horizontal,
                  onPressed: () => onChanged(choice),
                ),
              ),
            ],
          ],
        ),
      ),
      if (showError)
        IssueFieldError('Please choose an urgency level.', compact: horizontal),
    ],
  );
}

class _UrgencyOption extends StatelessWidget {
  const _UrgencyOption({
    required this.choice,
    required this.selected,
    required this.horizontal,
    required this.onPressed,
  });

  final IssueUrgencyChoice choice;
  final bool selected;
  final bool horizontal;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? _tint : Colors.white,
        foregroundColor: selected ? _color : issueMuted,
        side: BorderSide(
          color: selected
              ? _color
              : (horizontal ? maintenanceFieldBorder : issueBorder),
        ),
        animationDuration: horizontal
            ? const Duration(milliseconds: 175)
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        minimumSize: const Size(0, 64),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: horizontal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_horizontalIcon, size: 20),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      choice.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(choice.icon, size: 20),
                const SizedBox(height: 8),
                Text(
                  choice.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    ),
  );

  IconData get _horizontalIcon => switch (choice) {
    IssueUrgencyChoice.low => Icons.arrow_downward_rounded,
    IssueUrgencyChoice.mid => Icons.remove_circle_outline,
    IssueUrgencyChoice.high => Icons.warning_amber_rounded,
  };

  Color get _color => horizontal && choice == IssueUrgencyChoice.mid
      ? const Color(0xFF946313)
      : choice.color;

  Color get _tint => horizontal
      ? switch (choice) {
          IssueUrgencyChoice.low => issueSage,
          IssueUrgencyChoice.mid => const Color(0xFFFFF4DB),
          IssueUrgencyChoice.high => issueErrorBackground,
        }
      : choice.tint;
}

class IssueDescriptionField extends StatelessWidget {
  const IssueDescriptionField({
    super.key,
    required this.controller,
    required this.validate,
    this.counterInside = false,
  });

  static const maxLength = 300;
  static const minLength = 10;

  final TextEditingController controller;
  final bool validate;
  final bool counterInside;

  static String? errorFor(String value) =>
      value.trim().characters.length < minLength
      ? 'Describe the issue in at least $minLength characters.'
      : null;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      IssueLabel(
        counterInside ? 'What Is the Problem?' : 'What is the problem?',
        required: true,
        compact: counterInside,
      ),
      const SizedBox(height: 8),
      if (counterInside)
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final error = validate ? errorFor(value.text) : null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: 148,
                      child: NotificationListener<ScrollUpdateNotification>(
                        // The page dismisses the keyboard on drag. Keep
                        // description drags local to the editor.
                        onNotification: (notification) =>
                            notification.dragDetails != null,
                        child: _input(context, error: error),
                      ),
                    ),
                    PositionedDirectional(
                      end: 16,
                      bottom: 10,
                      child: Text(
                        '${value.text.characters.length} / $maxLength',
                        style: const TextStyle(color: issueMuted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                if (error != null) IssueFieldError(error, compact: true),
              ],
            );
          },
        )
      else
        _input(context),
    ],
  );

  Widget _input(BuildContext context, {String? error}) => TextFormField(
    controller: controller,
    autovalidateMode: !counterInside && validate
        ? AutovalidateMode.always
        : AutovalidateMode.disabled,
    validator: (value) => errorFor(value ?? ''),
    buildCounter:
        (
          context, {
          required currentLength,
          required isFocused,
          required maxLength,
        }) => counterInside
        ? null
        : Text(
            '$currentLength / $maxLength',
            style: const TextStyle(color: issueMuted, fontSize: 12),
          ),
    keyboardType: TextInputType.multiline,
    textInputAction: counterInside ? TextInputAction.newline : null,
    textCapitalization: TextCapitalization.sentences,
    style: const TextStyle(color: issueText, fontSize: 16),
    textAlignVertical: counterInside ? TextAlignVertical.top : null,
    expands: counterInside,
    minLines: counterInside ? null : 4,
    maxLines: counterInside ? null : 6,
    maxLength: maxLength,
    maxLengthEnforcement: counterInside ? MaxLengthEnforcement.enforced : null,
    decoration: InputDecoration(
      hintText: 'Describe the issue in detail',
      hintStyle: TextStyle(
        color: issueMuted,
        fontSize: counterInside ? 14 : 15,
      ),
      contentPadding: counterInside
          ? EdgeInsets.fromLTRB(
              16,
              16,
              16,
              20 + MediaQuery.textScalerOf(context).scale(12) * 1.4,
            )
          : const EdgeInsets.all(16),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: _border(
        error == null
            ? (counterInside ? maintenanceFieldBorder : issueBorder)
            : issueError,
      ),
      focusedBorder: _border(error == null ? issueGreen : issueError),
      errorBorder: _border(issueError),
      focusedErrorBorder: _border(issueError),
      errorStyle: const TextStyle(color: issueError),
      errorMaxLines: 3,
    ),
  );

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
}

class IssueFieldError extends StatelessWidget {
  const IssueFieldError(this.message, {super.key, this.compact = false});

  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: compact ? 6 : 4),
    child: Text(
      message,
      style: TextStyle(color: issueError, fontSize: compact ? 13 : 14),
    ),
  );
}
