import 'dart:typed_data';

import '../../models/enums.dart';
import '../../models/issue.dart';
import '../../models/issue_photo.dart';
import '../../repositories/issue_repository.dart';
import 'mock_store.dart';

class MockIssueRepository implements IssueRepository {
  MockIssueRepository(this._store);

  static const maxPhotosPerIssue = 3;

  final MockStore _store;

  List<IssuePhoto> _signedPhotosForIssue(String issueId) => [
    for (final photo in _store.photosForIssue(issueId))
      photo.copyWith(signedUrl: 'mock://signed/${photo.storagePath}'),
  ];

  @override
  Future<String?> getTenantUnitId() async => _store.currentTenantUnitId();

  @override
  Future<Issue> saveDraft(IssueDraftInput input) async {
    final user = _store.currentUser;
    if (input.unitId.trim().isEmpty) {
      throw const IssueValidationException(
        'Select a property or unit before saving a draft.',
      );
    }
    if (!_store.canAccessUnit(user, input.unitId)) {
      throw const IssueAccessDeniedException(
        'You do not have access to the selected unit.',
      );
    }

    final now = DateTime.now().toUtc();
    final unit = _store.units[input.unitId];
    final existingId = input.issueId;

    if (existingId != null) {
      final existing = _store.issues[existingId];
      if (existing == null) {
        throw const IssueNotFoundException('Draft not found.');
      }
      if (!existing.isDraft || existing.reportedBy != user.userId) {
        throw const IssueAccessDeniedException(
          'You can only edit your own unpublished drafts.',
        );
      }

      final updated = existing.copyWith(
        unitId: input.unitId,
        title: input.title.trim(),
        category: input.category.trim(),
        urgency: input.urgency,
        description: input.description.trim(),
        updatedAt: now,
        unitNumber: unit?.unitNumber,
        reporterName: user.fullName,
        reporterAvatarUrl: user.avatarUrl,
        photos: _signedPhotosForIssue(existing.id),
      );
      _store.issues[existing.id] = updated;
      return updated;
    }

    final id = _store.nextId('issue');
    final created = Issue(
      id: id,
      ticketNo: '',
      unitId: input.unitId,
      reportedBy: user.userId,
      title: input.title.trim(),
      category: input.category.trim(),
      urgency: input.urgency,
      description: input.description.trim(),
      status: IssueStatus.reported,
      isDraft: true,
      createdAt: now,
      updatedAt: now,
      unitNumber: unit?.unitNumber,
      reporterName: user.fullName,
      reporterAvatarUrl: user.avatarUrl,
      photos: const [],
    );
    _store.issues[id] = created;
    return created;
  }

  @override
  Future<List<Issue>> listDrafts() async {
    final user = _store.currentUser;
    final drafts = [
      for (final issue in _store.issues.values)
        if (issue.isDraft && issue.reportedBy == user.userId)
          issue.copyWith(photos: _signedPhotosForIssue(issue.id)),
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return drafts;
  }

  @override
  Future<Issue> publishDraft(String issueId) async {
    final user = _store.currentUser;
    final existing = _store.issues[issueId];
    if (existing == null) {
      throw const IssueNotFoundException('Draft not found.');
    }
    if (!existing.isDraft) {
      throw const IssueValidationException('Issue has already been published.');
    }
    if (existing.reportedBy != user.userId) {
      throw const IssueAccessDeniedException(
        'Only the draft author can publish this draft.',
      );
    }
    if (!_store.canAccessUnit(user, existing.unitId)) {
      throw const IssueAccessDeniedException(
        'You no longer have access to this unit.',
      );
    }
    if (existing.title.trim().isEmpty ||
        existing.category.trim().isEmpty ||
        existing.description.trim().length < 10) {
      throw const IssueValidationException(
        'Complete all required fields before posting.',
      );
    }

    final now = DateTime.now().toUtc();
    final published = existing.copyWith(
      ticketNo: existing.ticketNo.isEmpty
          ? _store.nextTicketNo()
          : existing.ticketNo,
      status: IssueStatus.reported,
      isDraft: false,
      updatedAt: now,
      photos: _signedPhotosForIssue(issueId),
    );
    _store.issues[issueId] = published;
    return published;
  }

  @override
  Future<void> deleteDraft(String issueId) async {
    final user = _store.currentUser;
    final existing = _store.issues[issueId];
    if (existing == null) {
      throw const IssueNotFoundException('Draft not found.');
    }
    if (!existing.isDraft || existing.reportedBy != user.userId) {
      throw const IssueAccessDeniedException(
        'Only your own unpublished drafts can be deleted.',
      );
    }

    final photos = _store.photosForIssue(issueId);
    for (final photo in photos) {
      _store.photos.remove(photo.id);
      _store.photoBytes.remove(photo.storagePath);
    }
    _store.issues.remove(issueId);
  }

  @override
  Future<IssuePhoto> uploadPhoto({
    required String issueId,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    if (bytes.isEmpty) {
      throw const IssueValidationException('Cannot upload an empty photo.');
    }
    final user = _store.currentUser;
    final issue = _store.issues[issueId];
    if (issue == null) {
      throw const IssueNotFoundException('Issue not found for photo upload.');
    }
    final canWrite = issue.isDraft
        ? issue.reportedBy == user.userId
        : _store.canAccessUnit(user, issue.unitId);
    if (!canWrite) {
      throw const IssueAccessDeniedException(
        'You do not have permission to upload photos to this issue.',
      );
    }

    final existingPhotos = _store.photosForIssue(issueId);
    if (existingPhotos.length >= maxPhotosPerIssue) {
      throw const IssueValidationException(
        'A maximum of $maxPhotosPerIssue photos is allowed per issue.',
      );
    }

    final photoId = _store.nextId('photo');
    final storagePath = IssuePhoto.buildStoragePath(
      issueId: issueId,
      photoId: photoId,
    );
    _store.photoBytes[storagePath] = Uint8List.fromList(bytes);

    final storedPhoto = IssuePhoto(
      id: photoId,
      issueId: issueId,
      storagePath: storagePath,
      uploadedBy: user.userId,
      createdAt: DateTime.now().toUtc(),
    );
    _store.photos[photoId] = storedPhoto;
    return storedPhoto.copyWith(signedUrl: 'mock://signed/$storagePath');
  }

  @override
  Future<void> deletePhoto({
    required String issueId,
    required String photoId,
  }) async {
    final user = _store.currentUser;
    final issue = _store.issues[issueId];
    if (issue == null) {
      throw const IssueNotFoundException('Issue not found.');
    }
    if (!issue.isDraft || issue.reportedBy != user.userId) {
      throw const IssueAccessDeniedException(
        'Photos can only be removed from your own unpublished drafts.',
      );
    }
    final photo = _store.photos[photoId];
    if (photo == null || photo.issueId != issueId) {
      throw const IssueNotFoundException('Photo not found.');
    }
    _store.photos.remove(photoId);
    _store.photoBytes.remove(photo.storagePath);
  }

  @override
  Future<String> getSignedPhotoUrl(
    String storagePath, {
    Duration expiresIn = const Duration(hours: 1),
  }) async {
    final user = _store.currentUser;
    IssuePhoto? match;
    for (final photo in _store.photos.values) {
      if (photo.storagePath == storagePath) {
        match = photo;
        break;
      }
    }
    if (match == null || !_store.photoBytes.containsKey(storagePath)) {
      throw const IssueNotFoundException('Photo object not found.');
    }
    final issue = _store.issues[match.issueId];
    if (issue == null || !_store.canReadIssue(user, issue)) {
      throw const IssueAccessDeniedException(
        'You do not have permission to view this photo.',
      );
    }
    return 'mock://signed/$storagePath?expires=${expiresIn.inSeconds}';
  }

  @override
  Future<List<IssuePhoto>> listIssuePhotos(
    String issueId, {
    bool withSignedUrls = true,
  }) async {
    final user = _store.currentUser;
    final issue = _store.issues[issueId];
    if (issue == null) {
      throw const IssueNotFoundException('Issue not found.');
    }
    if (!_store.canReadIssue(user, issue)) {
      throw const IssueAccessDeniedException(
        'You do not have permission to view photos for this issue.',
      );
    }
    if (!withSignedUrls) return _store.photosForIssue(issueId);
    return _signedPhotosForIssue(issueId);
  }

  @override
  Future<List<Issue>> listTimelineIssues({
    IssueStatus? status,
    String? searchQuery,
    int page = 0,
    int pageSize = 20,
  }) async {
    final user = _store.currentUser;
    final q = (searchQuery ?? '').trim().toLowerCase();

    final visible =
        [
          for (final issue in _store.issues.values)
            if (!issue.isDraft && _store.canReadIssue(user, issue))
              if (status == null || issue.status == status)
                if (q.isEmpty ||
                    (issue.reporterName ?? '').toLowerCase().contains(q) ||
                    issue.title.toLowerCase().contains(q) ||
                    issue.description.toLowerCase().contains(q) ||
                    (issue.unitNumber ?? '').toLowerCase().contains(q))
                  issue.copyWith(photos: _signedPhotosForIssue(issue.id)),
        ]..sort((a, b) {
          final byDate = b.createdAt.compareTo(a.createdAt);
          return byDate != 0 ? byDate : b.id.compareTo(a.id);
        });

    if (page < 0 || pageSize <= 0) return const [];
    final start = page * pageSize;
    if (start >= visible.length) return const [];
    final end = (start + pageSize).clamp(0, visible.length);
    return visible.sublist(start, end);
  }
}
