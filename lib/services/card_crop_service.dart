import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

class CardCropService {
  const CardCropService._();

  /// Crops the image to the center card area based on the same proportions
  /// used by the scanner overlay:
  /// - width: 82% of image width
  /// - height: 38% of image height
  ///
  /// Returns JPEG bytes of the cropped region.
  static Uint8List cropToCardArea(
    Uint8List imageBytes, {
    double cropWidthFactor = 0.82,
    double cropHeightFactor = 0.38,
    int jpegQuality = 90,
  }) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw Exception('Failed to decode image for cropping.');
    }

    final imageWidth = decoded.width;
    final imageHeight = decoded.height;

    final cropWidth = math.max(1, (imageWidth * cropWidthFactor).round());
    final cropHeight = math.max(1, (imageHeight * cropHeightFactor).round());

    final left = math.max(0, ((imageWidth - cropWidth) / 2).round());
    final top = math.max(0, ((imageHeight - cropHeight) / 2).round());

    final safeWidth = math.min(cropWidth, imageWidth - left);
    final safeHeight = math.min(cropHeight, imageHeight - top);

    final cropped = img.copyCrop(
      decoded,
      x: left,
      y: top,
      width: safeWidth,
      height: safeHeight,
    );

    return Uint8List.fromList(
      img.encodeJpg(cropped, quality: jpegQuality),
    );
  }

  /// Same crop, but with optional padding around the detected card window.
  /// Positive padding expands the crop a bit.
  static Uint8List cropToCardAreaWithPadding(
    Uint8List imageBytes, {
    double cropWidthFactor = 0.82,
    double cropHeightFactor = 0.38,
    double horizontalPaddingFactor = 0.03,
    double verticalPaddingFactor = 0.03,
    int jpegQuality = 90,
  }) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw Exception('Failed to decode image for cropping.');
    }

    final imageWidth = decoded.width;
    final imageHeight = decoded.height;

    final baseCropWidth = imageWidth * cropWidthFactor;
    final baseCropHeight = imageHeight * cropHeightFactor;

    final paddedWidth =
        math.max(1, (baseCropWidth + (imageWidth * horizontalPaddingFactor * 2)).round());
    final paddedHeight =
        math.max(1, (baseCropHeight + (imageHeight * verticalPaddingFactor * 2)).round());

    final left = math.max(0, ((imageWidth - paddedWidth) / 2).round());
    final top = math.max(0, ((imageHeight - paddedHeight) / 2).round());

    final safeWidth = math.min(paddedWidth, imageWidth - left);
    final safeHeight = math.min(paddedHeight, imageHeight - top);

    final cropped = img.copyCrop(
      decoded,
      x: left,
      y: top,
      width: safeWidth,
      height: safeHeight,
    );

    return Uint8List.fromList(
      img.encodeJpg(cropped, quality: jpegQuality),
    );
  }
}