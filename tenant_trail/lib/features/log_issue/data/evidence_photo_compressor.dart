import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class PhotoCompressionException implements Exception {
  const PhotoCompressionException(this.message);

  final String message;

  @override
  String toString() => 'PhotoCompressionException: $message';
}

typedef CompressEvidencePhoto = Future<Uint8List> Function(XFile file);

Future<Uint8List> compressEvidencePhoto(
  XFile file, {
  int maxDimension = 1920,
  int quality = 80,
}) async {
  try {
    final compressed = await FlutterImageCompress.compressWithFile(
      file.path,
      minWidth: maxDimension,
      minHeight: maxDimension,
      quality: quality,
      format: CompressFormat.jpeg,
    );
    if (compressed == null || compressed.isEmpty) {
      throw const PhotoCompressionException(
        'Could not compress the selected photo.',
      );
    }
    return compressed;
  } on PhotoCompressionException {
    rethrow;
  } on PlatformException catch (error) {
    throw PhotoCompressionException(
      error.message ?? 'Image compression failed.',
    );
  } catch (_) {
    throw const PhotoCompressionException(
      'Could not prepare the photo for upload.',
    );
  }
}
