import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/repair_issue.dart';
import '../models/rental_property.dart';
import 'evidence_camera_screen.dart';
import 'issue_form_fields.dart';
import 'issue_widgets.dart';

class LogIssueForm extends StatefulWidget {
  const LogIssueForm({
    super.key,
    this.initialDraft,
    this.saveDraft,
    this.postIssue,
    this.location,
    this.draftLocation,
    this.locationFieldBuilder,
    this.onPosted,
    this.recoverLostEvidence = false,
  });

  final RepairIssueDraft? initialDraft;
  final Future<void> Function(RepairIssueDraft)? saveDraft;
  final Future<void> Function(RepairIssue)? postIssue;
  final RentalLocationIds? location;
  final RentalLocationIds? draftLocation;
  final Widget Function(bool showError)? locationFieldBuilder;
  final VoidCallback? onPosted;
  final bool recoverLostEvidence;

  @override
  State<LogIssueForm> createState() => _LogIssueFormState();
}

class _LogIssueFormState extends State<LogIssueForm> {
  final _description = TextEditingController();
  final _scroll = ScrollController();
  final _picker = ImagePicker();
  final _photos = <XFile>[];
  String? _category;
  IssueUrgencyChoice? _urgency;
  bool _validate = false;
  bool _posting = false;
  bool _saving = false;
  bool _picking = false;

  bool get _busy => _posting || _saving || _picking;

  bool get _missingLocation =>
      widget.locationFieldBuilder != null && widget.location == null;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    if (draft != null) {
      _category = draft.category == 'Other' ? 'Others' : draft.category;
      _urgency = draft.urgency;
      _description.text = draft.description;
      _photos.addAll(draft.photos.take(IssuePhotos.maxPhotos));
    }
    if (widget.recoverLostEvidence && Platform.isAndroid) _recoverPhotos();
  }

  Future<void> _recoverPhotos() async {
    _picking = true;
    try {
      final response = await _picker.retrieveLostData();
      if (!mounted) return;
      final files = response.files;
      if (files != null) {
        setState(() {
          final existingPaths = _photos.map((photo) => photo.path).toSet();
          _photos.addAll(
            files
                .where((file) => existingPaths.add(file.path))
                .take(IssuePhotos.maxPhotos - _photos.length),
          );
        });
      } else if (response.exception != null) {
        _feedback('Couldn\'t recover the photo. Please try adding it again.');
      }
    } catch (_) {
      if (mounted) {
        _feedback('Couldn\'t recover the photo. Please try adding it again.');
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _feedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addEvidence({required bool capture}) async {
    if (_busy || _photos.length >= IssuePhotos.maxPhotos) return;
    FocusScope.of(context).unfocus();
    setState(() => _picking = true);
    try {
      final photo = capture
          ? await Navigator.of(context).push<XFile>(
              MaterialPageRoute(builder: (_) => const EvidenceCameraScreen()),
            )
          : await _picker.pickImage(
              source: ImageSource.gallery,
              maxWidth: 1920,
              maxHeight: 1920,
              requestFullMetadata: false,
            );
      if (mounted && photo != null) setState(() => _photos.add(photo));
    } on PlatformException catch (error) {
      if (mounted) {
        _feedback(switch (error.code) {
          'photo_access_denied' || 'photo_access_restricted' =>
            'Photo access is unavailable. Check your device settings.',
          _ => _pickerError(capture),
        });
      }
    } catch (_) {
      if (mounted) _feedback(_pickerError(capture));
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  String _pickerError(bool capture) => capture
      ? 'Couldn\'t capture a photo. Please try again.'
      : 'Couldn\'t select an image. Please try again.';

  Future<void> _saveDraft() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final save = widget.saveDraft;
    if (save == null) {
      _feedback('Draft saving is currently unavailable.');
      return;
    }
    setState(() => _saving = true);
    try {
      final location = widget.draftLocation;
      await save((
        propertyId: location?.propertyId,
        unitId: location?.unitId,
        category: _category,
        urgency: _urgency,
        description: _description.text,
        photos: List.unmodifiable(_photos),
      ));
      if (mounted) _feedback('Draft saved.');
    } catch (_) {
      if (mounted) _feedback('Couldn\'t save the draft. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _post() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final location = widget.location;
    final category = _category;
    final urgency = _urgency;
    final description = _description.text.trim();
    if (_missingLocation ||
        category == null ||
        urgency == null ||
        IssueDescriptionField.errorFor(description) != null) {
      setState(() => _validate = true);
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
      return;
    }
    setState(() => _validate = false);
    final post = widget.postIssue;
    if (post == null) {
      _feedback('Timeline posting is currently unavailable.');
      return;
    }
    if (location == null) {
      _feedback(
        'Your rental unit is unavailable. Please try again once it is linked to your account.',
      );
      return;
    }
    setState(() => _posting = true);
    try {
      await post(
        RepairIssue(
          propertyId: location.propertyId,
          unitId: location.unitId,
          category: category,
          urgency: urgency,
          description: description,
          photos: _photos,
          postedAt: DateTime.now().toUtc(),
        ),
      );
      if (!mounted) return;
      widget.onPosted?.call();
      setState(() {
        _category = null;
        _urgency = null;
        _description.clear();
        _photos.clear();
      });
      _scroll.jumpTo(0);
      _feedback('Report posted to Timeline.');
    } catch (_) {
      if (mounted) _feedback('Couldn\'t post the report. Please try again.');
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: issueBackground,
    appBar: buildIssueAppBar(
      context,
      _busy ? null : _saveDraft,
      subtleDraft: true,
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: AbsorbPointer(
              absorbing: _posting,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: const Text(
                      'Create Maintenance Entry',
                      style: TextStyle(
                        color: issueText,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_validate)
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _description,
                      builder: (context, value, _) {
                        if (!_missingLocation &&
                            _category != null &&
                            _urgency != null &&
                            IssueDescriptionField.errorFor(value.text) ==
                                null) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Semantics(
                            liveRegion: true,
                            child: const IssueNotice(
                              'Review the highlighted fields before posting.',
                              isError: true,
                            ),
                          ),
                        );
                      },
                    ),
                  if (widget.locationFieldBuilder
                      case final buildLocation?) ...[
                    buildLocation(_validate && _missingLocation),
                    const SizedBox(height: 24),
                  ],
                  IssueCategoryField(
                    compact: true,
                    otherLabel: 'Others',
                    value: _category,
                    onChanged: (value) => setState(() => _category = value),
                    showError: _validate && _category == null,
                  ),
                  const SizedBox(height: 24),
                  IssueUrgencyField(
                    value: _urgency,
                    onChanged: (value) => setState(() => _urgency = value),
                    showError: _validate && _urgency == null,
                    horizontal: true,
                  ),
                  const SizedBox(height: 24),
                  IssueDescriptionField(
                    controller: _description,
                    validate: _validate,
                    counterInside: true,
                  ),
                  const SizedBox(height: 24),
                  IssuePhotos(
                    thumbnails: [
                      for (final photo in _photos)
                        Image.file(
                          File(photo.path),
                          fit: BoxFit.cover,
                          cacheWidth: 384,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: issueMuted,
                            ),
                          ),
                        ),
                    ],
                    onGallery: () => _addEvidence(capture: false),
                    onCamera: () => _addEvidence(capture: true),
                    onRemove: (index) =>
                        setState(() => _photos.removeAt(index)),
                    busy: _busy,
                  ),
                  const SizedBox(height: 16),
                  const IssueNotice(
                    'Date and time are added automatically when you post. Posted reports cannot be edited.',
                    compact: true,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _post,
                    style: FilledButton.styleFrom(
                      backgroundColor: issueGreen,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(12),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_posting)
                          const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: issueGreen,
                            ),
                          )
                        else
                          const Icon(Icons.send_rounded, size: 18),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _posting ? 'Posting…' : 'Post to Timeline',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
