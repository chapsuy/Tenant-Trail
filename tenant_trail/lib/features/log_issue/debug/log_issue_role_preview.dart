import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import '../landlord_log_issue_screen.dart';
import '../models/repair_issue.dart';
import '../tenant_log_issue_screen.dart';
import '../widgets/issue_widgets.dart';
import '../widgets/property_unit_field.dart';

class LogIssueRolePreview extends StatefulWidget {
  const LogIssueRolePreview({super.key, required this.loadProperties});

  final LoadRentalProperties loadProperties;

  @override
  State<LogIssueRolePreview> createState() => _LogIssueRolePreviewState();
}

class _LogIssueRolePreviewState extends State<LogIssueRolePreview> {
  RepairIssueDraft? _landlordDraft;
  RepairIssueDraft? _tenantDraft;

  void _open(Widget screen) {
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: issueBackground,
      appBar: AppBar(
        backgroundColor: issueBackground,
        foregroundColor: issueGreen,
        title: const Text('Log Issue Preview'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(20),
              children: [
                FilledButton(
                  onPressed: () => _open(
                    LandlordLogIssueScreen(
                      loadProperties: widget.loadProperties,
                      initialDraft: _landlordDraft,
                      saveDraft: (draft) async => _landlordDraft = draft,
                      // The Android picker returns lost files without a role.
                      recoverLostEvidence: false,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: issueGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Landlord'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _open(
                    TenantLogIssueScreen(
                      initialDraft: _tenantDraft,
                      saveDraft: (draft) async => _tenantDraft = draft,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: issueGreen,
                    side: const BorderSide(color: issueGreen),
                  ),
                  child: const Text('Tenant'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
