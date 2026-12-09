enum UserRole {
  landlord('landlord', 'Landlord'),
  tenant('tenant', 'Tenant');

  const UserRole(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static UserRole fromDb(String value) => UserRole.values.firstWhere(
    (role) => role.dbValue == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown UserRole'),
  );

  static UserRole? tryFromDb(String? value) {
    if (value == null || value.isEmpty) return null;
    for (final role in UserRole.values) {
      if (role.dbValue == value) return role;
    }
    return null;
  }
}

enum IssueStatus {
  reported('reported', 'Reported'),
  acknowledged('acknowledged', 'Acknowledged'),
  scheduled('scheduled', 'Scheduled'),
  inProgress('in_progress', 'In Progress'),
  resolved('resolved', 'Resolved'),
  declined('declined', 'Declined');

  const IssueStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static IssueStatus fromDb(String value) => IssueStatus.values.firstWhere(
    (status) => status.dbValue == value,
    orElse: () =>
        throw ArgumentError.value(value, 'value', 'Unknown IssueStatus'),
  );
}

enum Urgency {
  low('low', 'Low'),
  mid('mid', 'Mid'),
  high('high', 'High');

  const Urgency(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static Urgency fromDb(String value) => Urgency.values.firstWhere(
    (urgency) => urgency.dbValue == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown Urgency'),
  );
}

enum IssueEventType {
  reported('reported', 'Issue Reported'),
  acknowledged('acknowledged', 'Acknowledged'),
  responsibilityConfirmed(
    'responsibility_confirmed',
    'Responsibility Confirmed',
  ),
  scheduled('scheduled', 'Scheduled'),
  scheduleConfirmed('schedule_confirmed', 'Schedule Confirmed'),
  rescheduleRequested('reschedule_requested', 'Reschedule Requested'),
  inProgress('in_progress', 'In Progress'),
  resolved('resolved', 'Resolved'),
  declined('declined', 'Declined');

  const IssueEventType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static IssueEventType fromDb(String value) =>
      IssueEventType.values.firstWhere(
        (type) => type.dbValue == value,
        orElse: () =>
            throw ArgumentError.value(value, 'value', 'Unknown IssueEventType'),
      );
}

enum ScheduleStatus {
  proposed('proposed', 'Proposed'),
  confirmed('confirmed', 'Confirmed'),
  rescheduleRequested('reschedule_requested', 'Reschedule Requested');

  const ScheduleStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ScheduleStatus fromDb(String value) =>
      ScheduleStatus.values.firstWhere(
        (status) => status.dbValue == value,
        orElse: () =>
            throw ArgumentError.value(value, 'value', 'Unknown ScheduleStatus'),
      );
}
