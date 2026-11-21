import 'package:material_ui/material_ui.dart';

import 'models/rental_property.dart';
import 'models/repair_issue.dart';
import 'widgets/log_issue_form.dart';

class TenantLogIssueScreen extends StatelessWidget {
  const TenantLogIssueScreen({
    super.key,
    this.rentalLocation,
    this.initialDraft,
    this.saveDraft,
    this.postIssue,
  });

  /// The rental association provided by the signed-in tenant's account.
  final RentalLocationIds? rentalLocation;

  /// The saved draft for this tenant, supplied by the caller.
  final RepairIssueDraft? initialDraft;
  final Future<void> Function(RepairIssueDraft)? saveDraft;
  final Future<void> Function(RepairIssue)? postIssue;

  @override
  Widget build(BuildContext context) => LogIssueForm(
    location: rentalLocation,
    initialDraft: initialDraft,
    saveDraft: saveDraft,
    postIssue: postIssue,
  );
}
