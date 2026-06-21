import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  static final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Takes an image file path and returns raw OCR text
  static Future<String> extractText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognized = await _recognizer.processImage(inputImage);
    return recognized.text;
  }

  /// Clean up when done
  static Future<void> dispose() async {
    await _recognizer.close();
  }
}
