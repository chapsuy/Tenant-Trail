class IssuePhoto {
  const IssuePhoto({
    required this.id,
    required this.issueId,
    required this.storagePath,
    required this.uploadedBy,
    required this.createdAt,
    this.signedUrl,
  });

  static const bucketName = 'issue-photos';

  final String id;
  final String issueId;
  final String storagePath;
  final String uploadedBy;
  final DateTime createdAt;

  final String? signedUrl;

  String get bucketObjectPath {
    const prefix = '$bucketName/';
    return storagePath.startsWith(prefix)
        ? storagePath.substring(prefix.length)
        : storagePath;
  }

  static String buildStoragePath({
    required String issueId,
    required String photoId,
  }) => '$bucketName/$issueId/$photoId.jpg';

  static String buildObjectPath({
    required String issueId,
    required String photoId,
  }) => '$issueId/$photoId.jpg';

  factory IssuePhoto.fromJson(Map<String, dynamic> json) => IssuePhoto(
    id: json['id'] as String,
    issueId: json['issue_id'] as String,
    storagePath: json['storage_path'] as String,
    uploadedBy: json['uploaded_by'] as String,
    createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
    signedUrl: json['signed_url'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'issue_id': issueId,
    'storage_path': storagePath,
    'uploaded_by': uploadedBy,
    'created_at': createdAt.toUtc().toIso8601String(),
  };

  IssuePhoto copyWith({
    String? id,
    String? issueId,
    String? storagePath,
    String? uploadedBy,
    DateTime? createdAt,
    String? signedUrl,
  }) => IssuePhoto(
    id: id ?? this.id,
    issueId: issueId ?? this.issueId,
    storagePath: storagePath ?? this.storagePath,
    uploadedBy: uploadedBy ?? this.uploadedBy,
    createdAt: createdAt ?? this.createdAt,
    signedUrl: signedUrl ?? this.signedUrl,
  );
}
