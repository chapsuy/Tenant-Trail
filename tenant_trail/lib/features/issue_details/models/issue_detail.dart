import 'package:material_ui/material_ui.dart';
import '../../../core/theme/issue_details_colors.dart';

enum DetailRole { landlord, tenant }

/// Same names as the timeline's statuses, so they can be mapped with `.name`.
enum DetailStatus {
  reported('Reported', DetailColors.reported),
  acknowledged('Acknowledged', DetailColors.acknowledged),
  inProgress('In Progress', DetailColors.inProgress),
  resolved('Resolved', DetailColors.resolved);

  const DetailStatus(this.label, this.color);
  final String label;
  final Color color;
}

enum DetailUrgency {
  low('Low', DetailColors.low),
  mid('Mid', DetailColors.mid),
  high('High', DetailColors.high);

  const DetailUrgency(this.label, this.color);
  final String label;
  final Color color;
}

class IssueNote {
  final String author;
  final bool byLandlord;
  final DateTime createdAt;
  final String text;

  const IssueNote({
    required this.author,
    required this.byLandlord,
    required this.createdAt,
    required this.text,
  });
}

class IssueSchedule {
  final DateTime start;
  final DateTime end;
  final String proposedBy;
  final bool confirmed;

  const IssueSchedule({
    required this.start,
    required this.end,
    this.proposedBy = 'Landlord',
    this.confirmed = false,
  });

  IssueSchedule confirm() => IssueSchedule(
        start: start,
        end: end,
        proposedBy: proposedBy,
        confirmed: true,
      );
}

/// Draft shape of an issue's detail. Field names can become the API contract.
class IssueDetail {
  IssueDetail({
    required this.id,
    required this.ticketNo,
    required this.title,
    required this.description,
    required this.unit,
    required this.reporterName,
    required this.status,
    required this.urgency,
    required this.createdAt,
    required this.statusTimes,
    required this.photoUrls,
    required this.notes,
    this.schedule,
  });

  final String id;
  final String ticketNo; // e.g. "TRE-0492"
  final String title;
  final String description;
  final String unit;
  final String reporterName;
  final DetailStatus status;
  final DetailUrgency urgency;
  final DateTime createdAt;

  /// When each status was reached (used by the status trail).
  final Map<DetailStatus, DateTime> statusTimes;
  final List<String> photoUrls; // empty string = placeholder
  final List<IssueNote> notes;
  final IssueSchedule? schedule;

  IssueDetail copyWith({
    DetailStatus? status,
    Map<DetailStatus, DateTime>? statusTimes,
    List<String>? photoUrls,
    List<IssueNote>? notes,
    IssueSchedule? schedule,
  }) =>
      IssueDetail(
        id: id,
        ticketNo: ticketNo,
        title: title,
        description: description,
        unit: unit,
        reporterName: reporterName,
        status: status ?? this.status,
        urgency: urgency,
        createdAt: createdAt,
        statusTimes: statusTimes ?? this.statusTimes,
        photoUrls: photoUrls ?? this.photoUrls,
        notes: notes ?? this.notes,
        schedule: schedule ?? this.schedule,
      );

  /// Changes the status and records the time it happened.
  IssueDetail moveTo(DetailStatus next) => copyWith(
        status: next,
        statusTimes: {...statusTimes, next: DateTime.now()},
      );
}

// ---- Small date helpers (no extra package needed) ----

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

String fmtDateYear(DateTime d) => '${fmtDate(d)}, ${d.year}';

String fmtTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}

String _fmt24(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String fmtRange(DateTime s, DateTime e) =>
    '${fmtDate(s)}, ${_fmt24(s)} – ${_fmt24(e)}';

String fmtAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}
