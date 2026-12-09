import 'issue_detail.dart';

enum TrailState { done, current, pending }

class TrailStep {
  final String title;
  final String subtitle;
  final TrailState state;
  final String? badge; // e.g. "UPDATED STATUS"
  final String? note; // e.g. "Awaiting confirmation from Tenant"

  const TrailStep({
    required this.title,
    required this.subtitle,
    required this.state,
    this.badge,
    this.note,
  });
}

/// Short trail shown while the issue is still "Reported".
List<TrailStep> shortTrail(IssueDetail d) => [
      TrailStep(
        title: 'Issue Reported',
        subtitle: '${fmtDateYear(d.createdAt)} • ${fmtTime(d.createdAt)}',
        state: TrailState.done,
      ),
      const TrailStep(
        title: 'Awaiting Acknowledgement',
        subtitle: 'Not started',
        state: TrailState.pending,
      ),
    ];

/// Full trail for the History tab. It is built from `d.status`, so when the
/// status changes the trail updates by itself.
List<TrailStep> fullTrail(IssueDetail d) {
  String at(DetailStatus s) {
    final t = d.statusTimes[s];
    return t == null ? '' : ' • ${fmtTime(t)}';
  }

  final sch = d.schedule;
  final TrailStep scheduled;
  if (sch == null) {
    scheduled = const TrailStep(
      title: 'Scheduled',
      subtitle: 'Not scheduled yet',
      state: TrailState.pending,
    );
  } else if (sch.confirmed) {
    scheduled = TrailStep(
      title: 'Scheduled',
      subtitle: 'Confirmed by Tenant • ${fmtRange(sch.start, sch.end)}',
      state: TrailState.done,
    );
  } else {
    scheduled = TrailStep(
      title: 'Scheduled',
      subtitle: 'Proposed by ${sch.proposedBy} • ${fmtRange(sch.start, sch.end)}',
      state: TrailState.current,
      note: 'Awaiting confirmation from Tenant',
    );
  }

  final TrailStep inProgress;
  if (d.status == DetailStatus.inProgress) {
    inProgress = TrailStep(
      title: 'In Progress',
      subtitle: 'Work started${at(DetailStatus.inProgress)}',
      state: TrailState.current,
    );
  } else if (d.status == DetailStatus.resolved) {
    inProgress = const TrailStep(
      title: 'In Progress',
      subtitle: 'Work completed',
      state: TrailState.done,
    );
  } else {
    inProgress = const TrailStep(
      title: 'In Progress — pending',
      subtitle: 'Awaiting scheduled time',
      state: TrailState.pending,
    );
  }

  final resolved = d.status == DetailStatus.resolved
      ? TrailStep(
          title: 'Resolved',
          subtitle: 'Issue resolved${at(DetailStatus.resolved)}',
          state: TrailState.done,
        )
      : const TrailStep(
          title: 'Resolved — pending',
          subtitle: 'Not resolved yet',
          state: TrailState.pending,
        );

  return [
    TrailStep(
      title: 'Issue Reported',
      subtitle: 'Reported by ${d.reporterName} • ${fmtTime(d.createdAt)}',
      state: TrailState.done,
    ),
    TrailStep(
      title: 'Acknowledged',
      subtitle: 'Acknowledged by Landlord${at(DetailStatus.acknowledged)}',
      state: TrailState.done,
      badge: d.status == DetailStatus.acknowledged ? 'UPDATED STATUS' : null,
    ),
    const TrailStep(
      title: 'Responsibility Confirmed: Landlord',
      subtitle: 'Confirmed automatically, no tenant action needed',
      state: TrailState.done,
    ),
    scheduled,
    inProgress,
    resolved,
  ];
}
