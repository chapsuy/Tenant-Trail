import 'dart:typed_data';

import '../models/enums.dart';
import '../models/issue.dart';
import '../models/issue_photo.dart';

class IssueRepositoryException implements Exception {
  const IssueRepositoryException(this.message);

  final String message;

  @override
  String toString() => 'IssueRepositoryException: $message';
}

class IssueAccessDeniedException extends IssueRepositoryException {
  const IssueAccessDeniedException([super.message = 'Access denied.']);
}

class IssueNotFoundException extends IssueRepositoryException {
  const IssueNotFoundException([super.message = 'Issue not found.']);
}

class IssueValidationException extends IssueRepositoryException {
  const IssueValidationException(super.message);
}

abstract interface class IssueRepository {
  Future<String?> getTenantUnitId();

  Future<Issue> saveDraft(IssueDraftInput input);

  Future<List<Issue>> listDrafts();

  Future<Issue> publishDraft(String issueId);

  Future<void> deleteDraft(String issueId);

  Future<IssuePhoto> uploadPhoto({
    required String issueId,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  });

  Future<void> deletePhoto({required String issueId, required String photoId});

  Future<String> getSignedPhotoUrl(
    String storagePath, {
    Duration expiresIn = const Duration(hours: 1),
  });

  Future<List<IssuePhoto>> listIssuePhotos(
    String issueId, {
    bool withSignedUrls = true,
  });

  Future<List<Issue>> listTimelineIssues({
    IssueStatus? status,
    String? searchQuery,
    int page = 0,
    int pageSize = 20,
  });
}
