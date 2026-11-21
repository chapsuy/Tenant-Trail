import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:material_ui/material_ui.dart';

import 'issue_widgets.dart';

class EvidenceCameraScreen extends StatefulWidget {
  const EvidenceCameraScreen({super.key});

  @override
  State<EvidenceCameraScreen> createState() => _EvidenceCameraScreenState();
}

class _EvidenceCameraScreenState extends State<EvidenceCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _camera;
  Future<void> _cameraUpdates = Future<void>.value();
  XFile? _photo;
  String? _error;
  bool _foreground = true;
  bool _takingPhoto = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The permission prompt can make the app inactive before initialization.
    if (state == AppLifecycleState.inactive && _camera == null) return;
    final foreground = state == AppLifecycleState.resumed;
    if (foreground == _foreground) return;
    setState(() => _foreground = foreground);
    _updateCamera();
  }

  void _updateCamera() {
    _cameraUpdates = _cameraUpdates.then((_) => _syncCamera());
  }

  bool get _needsCamera => mounted && _foreground && _photo == null;

  Future<void> _syncCamera() async {
    if (!_needsCamera) {
      final camera = _camera;
      _camera = null;
      await _disposeCamera(camera);
      return;
    }
    if (_camera != null || _error != null) return;

    CameraController? camera;
    try {
      final cameras = await availableCameras();
      if (!_needsCamera) return;
      if (cameras.isEmpty) {
        setState(() => _error = 'No camera was found on this device.');
        return;
      }
      final lens = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      camera = CameraController(
        lens,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await camera.initialize();
      if (!_needsCamera) {
        await _disposeCamera(camera);
        return;
      }
      setState(() => _camera = camera);
    } catch (error) {
      await _disposeCamera(camera);
      if (!_needsCamera) return;
      final permissionDenied =
          error is CameraException &&
          const {
            'CameraAccessDenied',
            'CameraAccessDeniedWithoutPrompt',
            'CameraAccessRestricted',
          }.contains(error.code);
      setState(
        () => _error = permissionDenied
            ? 'Camera access is unavailable. Check your device settings and try again.'
            : 'Couldn\'t open the camera. Please try again.',
      );
    }
  }

  Future<void> _disposeCamera(CameraController? camera) async {
    try {
      await camera?.dispose();
    } on CameraException {
      // The platform may have already closed the camera.
    } on PlatformException {
      // Native camera cleanup can fail after the activity has detached.
    }
  }

  Future<void> _takePhoto() async {
    final camera = _camera;
    if (camera == null || _takingPhoto || !_needsCamera) return;
    setState(() => _takingPhoto = true);
    try {
      final photo = await camera.takePicture();
      if (!mounted ||
          !_foreground ||
          ModalRoute.of(context)?.isCurrent != true) {
        unawaited(_discard(photo));
        return;
      }
      setState(() => _photo = photo);
      _updateCamera();
    } catch (_) {
      if (mounted && _foreground && ModalRoute.of(context)?.isCurrent == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn\'t take the photo. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _takingPhoto = false);
    }
  }

  void _retake() {
    final photo = _photo;
    if (photo == null) return;
    setState(() => _photo = null);
    unawaited(_discard(photo));
    _updateCamera();
  }

  void _usePhoto() {
    final photo = _photo;
    if (photo == null || ModalRoute.of(context)?.isCurrent != true) return;
    _photo = null;
    Navigator.of(context).pop(photo);
  }

  Future<void> _discard(XFile photo) async {
    try {
      await File(photo.path).delete();
    } on FileSystemException {
      // The temporary file may have already been removed.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _foreground = false;
    _updateCamera();
    final photo = _photo;
    if (photo != null) unawaited(_discard(photo));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    final camera = _foreground ? _camera : null;
    final error = _error;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          tooltip: 'Close camera',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(photo == null ? 'Capture Photo' : 'Review Photo'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: photo != null
                    ? Image.file(File(photo.path), fit: BoxFit.contain)
                    : error != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      )
                    : camera != null
                    ? CameraPreview(camera)
                    : const CircularProgressIndicator(
                        color: Colors.white,
                        semanticsLabel: 'Opening camera',
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: photo != null
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _retake,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 48),
                            ),
                            child: const Text('Retake'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _usePhoto,
                            style: FilledButton.styleFrom(
                              backgroundColor: issueGreen,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 48),
                            ),
                            child: const Text('Use Photo'),
                          ),
                        ),
                      ],
                    )
                  : error == null
                  ? IconButton.filled(
                      tooltip: 'Take photo',
                      onPressed: camera != null && !_takingPhoto
                          ? _takePhoto
                          : null,
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(64),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        disabledBackgroundColor: Colors.white24,
                      ),
                      icon: const Icon(Icons.camera_alt_outlined),
                    )
                  : TextButton(
                      onPressed: () {
                        setState(() => _error = null);
                        _updateCamera();
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Retry'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
