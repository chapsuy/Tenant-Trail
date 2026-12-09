import '../models/issue_detail.dart';

/// Builds sample details for an issue, based on its status.
/// Replace with an API call later.
IssueDetail mockIssueDetail({
  required String id,
  required String title,
  required String unit,
  required DetailStatus status,
  required DetailUrgency urgency,
  required DateTime createdAt,
  required String reporterName,
}) {
  bool reached(DetailStatus s) => status.index >= s.index;
  final day = createdAt.add(const Duration(days: 1));

  return IssueDetail(
    id: id,
    ticketNo: 'TRE-${id.padLeft(4, '0')}',
    title: title,
    description:
        'The tenant reported "$title" in $unit. Please check the photos and notes for details.',
    unit: unit,
    reporterName: reporterName,
    status: status,
    urgency: urgency,
    createdAt: createdAt,
    statusTimes: {
      DetailStatus.reported: createdAt,
      if (reached(DetailStatus.acknowledged))
        DetailStatus.acknowledged: createdAt.add(const Duration(minutes: 30)),
      if (reached(DetailStatus.inProgress))
        DetailStatus.inProgress: createdAt.add(const Duration(hours: 3)),
      if (reached(DetailStatus.resolved))
        DetailStatus.resolved: createdAt.add(const Duration(days: 1)),
    },
    photoUrls: const ['', ''],
    notes: reached(DetailStatus.acknowledged)
        ? [
            IssueNote(
              author: reporterName,
              byLandlord: false,
              createdAt: createdAt.add(const Duration(minutes: 20)),
              text:
                  'The leak is getting slightly worse, placed a bucket underneath for now.',
            ),
            IssueNote(
              author: 'Landlord',
              byLandlord: true,
              createdAt: createdAt.add(const Duration(minutes: 45)),
              text:
                  'Plumber has been dispatched. Expected arrival between 9:00 and 11:00 AM.',
            ),
          ]
        : [],
    schedule: reached(DetailStatus.acknowledged)
        ? IssueSchedule(
            start: DateTime(day.year, day.month, day.day, 9),
            end: DateTime(day.year, day.month, day.day, 11),
            confirmed: reached(DetailStatus.inProgress),
          )
        : null,
  );
}
