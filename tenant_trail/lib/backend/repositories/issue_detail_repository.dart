import '../models/enums.dart';
import '../models/issue.dart';
import '../models/issue_detail_data.dart';
import '../models/issue_note.dart';
import '../models/issue_schedule.dart';

/// Issue details: history, notes, schedule, and the status actions.
///
/// Errors reuse the exception classes from `issue_repository.dart`:
/// - ISSUE_NOT_FOUND                           -> IssueNotFoundException
/// - NOT_LANDLORD, SAME_PARTY, UNAUTHENTICATED -> IssueAccessDeniedException
/// - INVALID_TRANSITION, INVALID_TIME_RANGE,
///   NOTHING_TO_CONFIRM, NOTHING_TO_RESCHEDULE -> IssueValidationException
///
/// Photos are not handled here. Use [IssueRepository.uploadPhoto] and
/// [IssueRepository.listIssuePhotos]; `getIssueDetail` already includes them.
abstract interface class IssueDetailRepository {
  /// Issue (with photos), events and notes oldest first, and the schedule
  /// if one exists.
  Future<IssueDetailData> getIssueDetail(String issueId);

  /// Landlord only.
  /// reported -> acknowledged | declined, in progress -> resolved.
  Future<Issue> changeStatus(String issueId, IssueStatus to);

  /// Landlord only. acknowledged | scheduled -> scheduled.
  Future<IssueSchedule> proposeSchedule({
    required String issueId,
    required DateTime startsAt,
    required DateTime endsAt,
  });

  /// The person who did not propose the time. scheduled -> in progress.
  Future<IssueSchedule> confirmSchedule(String issueId);

  /// The person who did not propose the time. The issue stays scheduled until
  /// the landlord proposes a new time.
  Future<IssueSchedule> requestReschedule(String issueId, {String? message});

  /// Anyone in the issue's unit. Notes cannot be edited or deleted.
  Future<IssueNote> addNote({required String issueId, required String body});

  /// Notes oldest first. Emits the current list, then again on every change.
  Stream<List<IssueNote>> watchNotes(String issueId);
}
