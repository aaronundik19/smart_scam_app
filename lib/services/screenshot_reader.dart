import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'screenshot_parser.dart';

/// Picks a screenshot and reads its text with on-device text recognition
/// (Google ML Kit). The image is not uploaded or saved.
class ScreenshotReader {
  /// Text recognition is only available in the Android and iOS apps.
  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Returns `null` if the user cancels.
  static Future<ScreenshotText?> pickAndRead() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return null;

    final image = await decodeImageFromList(await file.readAsBytes());
    final height = image.height.toDouble();
    image.dispose();

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized =
          await recognizer.processImage(InputImage.fromFilePath(file.path));
      return ScreenshotParser.parse(
        [
          for (final block in recognized.blocks)
            for (final line in block.lines)
              OcrLine(
                line.text,
                top: line.boundingBox.top,
                bottom: line.boundingBox.bottom,
                left: line.boundingBox.left,
              ),
        ],
        imageHeight: height,
      );
    } finally {
      await recognizer.close();
    }
  }
}
