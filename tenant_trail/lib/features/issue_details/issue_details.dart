// Public entry point of the issue details feature.
// Other features import only this file:
//   import 'package:tenant_trail/features/issue_details/issue_details.dart';
export 'issue_details_screen.dart';
export 'data/mock_issue_details.dart';
export 'models/issue_detail.dart'
    show
        DetailRole,
        DetailStatus,
        DetailUrgency,
        IssueDetail,
        IssueNote,
        IssueSchedule;
