import 'package:material_ui/material_ui.dart';

import 'widgets/issue_form_fields.dart';
import 'widgets/issue_widgets.dart';

class TenantLogIssueScreen extends StatefulWidget {
  const TenantLogIssueScreen({super.key});

  @override
  State<TenantLogIssueScreen> createState() => _TenantLogIssueScreenState();
}

class _TenantLogIssueScreenState extends State<TenantLogIssueScreen> {
  final _description = TextEditingController();
  final _scroll = ScrollController();
  final _previews = <IconData>[];
  String? _category;
  IssueUrgencyChoice? _urgency;
  bool _showErrors = false;

  @override
  void dispose() {
    _description.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _post() {
    FocusScope.of(context).unfocus();
    if (_category == null ||
        _urgency == null ||
        IssueDescriptionField.errorFor(_description.text) != null) {
      setState(() => _showErrors = true);
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
      return;
    }
    setState(() => _showErrors = false);
    _showFeedback('Timeline posting will be available in a later phase.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: issueBackground,
    appBar: AppBar(
      backgroundColor: issueBackground,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: issueGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.build_outlined,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          const Flexible(
            child: Text(
              'Tenant Trail',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: issueGreen,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    ),
    body: SafeArea(
      top: false,
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Report a repair issue',
                    style: TextStyle(
                      color: issueText,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const IssueLabel('Rental location'),
                const SizedBox(height: 8),
                const IssueNotice(
                  'Rental location unavailable in this preview.',
                ),
                const SizedBox(height: 24),
                IssueCategoryField(
                  value: _category,
                  showError: _showErrors && _category == null,
                  onChanged: (value) => setState(() => _category = value),
                ),
                const SizedBox(height: 20),
                IssueUrgencyField(
                  value: _urgency,
                  showError: _showErrors && _urgency == null,
                  onChanged: (value) => setState(() => _urgency = value),
                ),
                const SizedBox(height: 16),
                IssueDescriptionField(
                  controller: _description,
                  validate: _showErrors,
                  onSaveDraft: () {
                    FocusScope.of(context).unfocus();
                    _showFeedback(
                      'Draft saving will be available in a later phase.',
                    );
                  },
                ),
                const SizedBox(height: 20),
                IssuePhotos(
                  previews: _previews,
                  onAddPreview: (icon) => setState(() => _previews.add(icon)),
                  onRemove: (index) =>
                      setState(() => _previews.removeAt(index)),
                ),
                const SizedBox(height: 20),
                const IssueNotice(
                  'Date and time are added automatically when you post. '
                  'Posted reports cannot be edited.',
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _post,
                  style: FilledButton.styleFrom(
                    backgroundColor: issueGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text(
                    'Post to Timeline',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : IssueNavigation(
            onUnavailable: (label) =>
                _showFeedback('$label will be available in a later phase.'),
          ),
  );
}
