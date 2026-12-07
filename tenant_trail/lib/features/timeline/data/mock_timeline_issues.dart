import '../models/timeline_issue.dart';

DateTime _ago({int hours = 0, int days = 0}) =>
    DateTime.now().subtract(Duration(hours: hours, days: days));

/// Landlord sees issues from all of their units.
final List<TimelineIssue> mockLandlordIssues = [
  TimelineIssue(
    id: '1',
    title: 'Kitchen Sink Pipe Burst',
    unit: 'Unit 4B',
    tenantName: 'Mark Torres',
    status: IssueStatus.reported,
    priority: IssuePriority.high,
    createdAt: _ago(hours: 2),
  ),
  TimelineIssue(
    id: '2',
    title: 'A/C Maintenance Scheduled',
    unit: 'Unit 12A',
    tenantName: 'Lena Cruz',
    status: IssueStatus.acknowledged,
    priority: IssuePriority.mid,
    createdAt: _ago(hours: 5),
  ),
  TimelineIssue(
    id: '3',
    title: 'Noise Complaint: Unit 2C',
    unit: 'Unit 1C',
    tenantName: 'David Park',
    status: IssueStatus.inProgress,
    priority: IssuePriority.low,
    createdAt: _ago(days: 1),
  ),
  TimelineIssue(
    id: '4',
    title: 'Door Lock Replacement',
    unit: 'Unit 7B',
    tenantName: 'Anna Reyes',
    status: IssueStatus.resolved,
    priority: IssuePriority.high,
    createdAt: _ago(days: 27),
  ),
];

/// Tenant sees only the issues of their own unit.
final List<TimelineIssue> mockTenantIssues = [
  TimelineIssue(
    id: '1',
    title: 'Kitchen Sink Pipe Burst',
    unit: 'Unit 4B',
    tenantName: 'Mark Torres',
    status: IssueStatus.inProgress,
    priority: IssuePriority.high,
    createdAt: _ago(hours: 2),
  ),
  TimelineIssue(
    id: '5',
    title: 'A/C Maintenance Scheduled',
    unit: 'Unit 4B',
    tenantName: 'Mark Torres',
    status: IssueStatus.resolved,
    priority: IssuePriority.mid,
    createdAt: _ago(hours: 5),
  ),
  TimelineIssue(
    id: '6',
    title: 'Smart Lock Sync Issue',
    unit: 'Unit 4B',
    tenantName: 'Mark Torres',
    status: IssueStatus.resolved,
    priority: IssuePriority.low,
    createdAt: _ago(days: 1),
  ),
  TimelineIssue(
    id: '7',
    title: 'Door Lock Replacement',
    unit: 'Unit 4B',
    tenantName: 'Mark Torres',
    status: IssueStatus.resolved,
    priority: IssuePriority.high,
    createdAt: _ago(days: 27),
  ),
];
