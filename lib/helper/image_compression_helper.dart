import 'dart:io';

import 'package:panun_kaergar_provider/util/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageCompressionHelper {
  static const int _maxDimension = 2048;
  static const int _minDimension = 960;
  static const int _startQuality = 82;
  static const int _minQuality = 50;

  /// Compresses [source] to JPEG when it exceeds [targetMaxBytes].
  /// Returns the original file when already small enough or compression fails.
  static Future<XFile> compressForUpload(
    XFile source, {
    int? targetMaxBytes,
  }) async {
    final target = targetMaxBytes ?? AppConstants.uploadCompressionTargetBytes;

    try {
      final bytes = await source.readAsBytes();
      if (bytes.length <= target) {
        return source;
      }

      img.Image? decoded = img.decodeImage(bytes);
      if (decoded == null) {
        return source;
      }

      var working = _resizeIfNeeded(decoded, _maxDimension);
      var encoded = _encodeUnderTarget(working, target);
      if (encoded != null) {
        return _writeTempJpeg(encoded);
      }

      var dimension = _maxDimension;
      while (dimension > _minDimension) {
        dimension = (dimension * 0.75).round();
        working = _resizeIfNeeded(decoded, dimension);
        encoded = _encodeUnderTarget(working, target);
        if (encoded != null) {
          return _writeTempJpeg(encoded);
        }
      }

      if (kDebugMode) {
        debugPrint(
          'ImageCompressionHelper: could not compress below $target bytes, using best effort',
        );
      }
      return _writeTempJpeg(img.encodeJpg(working, quality: _minQuality));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('ImageCompressionHelper error: $e');
      }
      return source;
    }
  }

  static img.Image _resizeIfNeeded(img.Image image, int maxDimension) {
    if (image.width <= maxDimension && image.height <= maxDimension) {
      return image;
    }

    if (image.width >= image.height) {
      return img.copyResize(image, width: maxDimension);
    }
    return img.copyResize(image, height: maxDimension);
  }

  static List<int>? _encodeUnderTarget(img.Image image, int targetMaxBytes) {
    for (var quality = _startQuality; quality >= _minQuality; quality -= 8) {
      final encoded = img.encodeJpg(image, quality: quality);
      if (encoded.length <= targetMaxBytes) {
        return encoded;
      }
    }
    return null;
  }

  static Future<XFile> _writeTempJpeg(List<int> bytes) async {
    final tempDir = await getTemporaryDirectory();
    final outPath = p.join(
      tempDir.path,
      'upload_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await File(outPath).writeAsBytes(bytes, flush: true);
    return XFile(outPath);
  }
}
