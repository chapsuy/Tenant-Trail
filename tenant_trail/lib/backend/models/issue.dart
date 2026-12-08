import 'enums.dart';
import 'issue_photo.dart';

class IssueDraftInput {
  const IssueDraftInput({
    this.issueId,
    required this.unitId,
    required this.title,
    required this.category,
    required this.urgency,
    required this.description,
  });

  final String? issueId;
  final String unitId;
  final String title;
  final String category;
  final Urgency urgency;
  final String description;
}

class Issue {
  Issue({
    required this.id,
    this.ticketNo = '',
    required this.unitId,
    required this.reportedBy,
    required this.title,
    required this.category,
    required this.urgency,
    required this.description,
    required this.status,
    required this.isDraft,
    required this.createdAt,
    required this.updatedAt,
    this.unitNumber,
    this.reporterName,
    this.reporterAvatarUrl,
    List<IssuePhoto> photos = const [],
  }) : photos = List.unmodifiable(photos);

  final String id;
  final String ticketNo;
  final String unitId;
  final String reportedBy;
  final String title;
  final String category;
  final Urgency urgency;
  final String description;
  final IssueStatus status;
  final bool isDraft;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String? unitNumber;
  final String? reporterName;
  final String? reporterAvatarUrl;
  final List<IssuePhoto> photos;

  factory Issue.fromJson(Map<String, dynamic> json) {
    final unit = json['units'] as Map<String, dynamic>?;
    final profile = json['profiles'] as Map<String, dynamic>?;
    final rawPhotos = json['issue_photos'] as List<dynamic>?;

    return Issue(
      id: json['id'] as String,
      ticketNo: (json['ticket_no'] as String?) ?? '',
      unitId: json['unit_id'] as String,
      reportedBy: json['reported_by'] as String,
      title: (json['title'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      urgency: Urgency.fromDb(json['urgency'] as String),
      description: (json['description'] as String?) ?? '',
      status: IssueStatus.fromDb(json['status'] as String),
      isDraft: (json['is_draft'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toUtc(),
      unitNumber:
          (json['unit_number'] as String?) ?? (unit?['unit_number'] as String?),
      reporterName:
          (json['reporter_name'] as String?) ??
          (profile?['full_name'] as String?),
      reporterAvatarUrl:
          (json['reporter_avatar_url'] as String?) ??
          (profile?['avatar_url'] as String?),
      photos: rawPhotos == null
          ? const []
          : [
              for (final item in rawPhotos)
                IssuePhoto.fromJson(item as Map<String, dynamic>),
            ],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticket_no': ticketNo,
    'unit_id': unitId,
    'reported_by': reportedBy,
    'title': title,
    'category': category,
    'urgency': urgency.dbValue,
    'description': description,
    'status': status.dbValue,
    'is_draft': isDraft,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
  };

  Issue copyWith({
    String? id,
    String? ticketNo,
    String? unitId,
    String? reportedBy,
    String? title,
    String? category,
    Urgency? urgency,
    String? description,
    IssueStatus? status,
    bool? isDraft,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? unitNumber,
    String? reporterName,
    String? reporterAvatarUrl,
    List<IssuePhoto>? photos,
  }) => Issue(
    id: id ?? this.id,
    ticketNo: ticketNo ?? this.ticketNo,
    unitId: unitId ?? this.unitId,
    reportedBy: reportedBy ?? this.reportedBy,
    title: title ?? this.title,
    category: category ?? this.category,
    urgency: urgency ?? this.urgency,
    description: description ?? this.description,
    status: status ?? this.status,
    isDraft: isDraft ?? this.isDraft,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    unitNumber: unitNumber ?? this.unitNumber,
    reporterName: reporterName ?? this.reporterName,
    reporterAvatarUrl: reporterAvatarUrl ?? this.reporterAvatarUrl,
    photos: photos ?? this.photos,
  );
}

String deriveIssueTitle({
  required String? category,
  required String description,
}) {
  final cleanCategory = (category ?? '').trim();
  final words = description
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(6)
      .join(' ');
  if (cleanCategory.isNotEmpty && words.isNotEmpty) {
    final snippet = words.length > 48 ? '${words.substring(0, 45)}...' : words;
    return '$cleanCategory: $snippet';
  }
  if (cleanCategory.isNotEmpty) return '$cleanCategory Issue';
  if (words.isNotEmpty) return words;
  return 'Maintenance Draft';
}
