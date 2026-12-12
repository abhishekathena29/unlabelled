import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'groq_label_reader.dart';

class CapturedLabel {
  const CapturedLabel({required this.imagePath, required this.reading});

  final String imagePath;
  final LabelReading reading;

  String get productName => reading.productName;

  /// The label as text, ready to review and decode.
  String get ingredients => reading.labelText;
}

/// Takes or picks a photo and reads its ingredient list with a Groq vision
/// model. The photo is sent to Groq only to read the text; it isn't stored.
class LabelCaptureService {
  LabelCaptureService({ImagePicker? picker, GroqLabelReader? reader})
    : _picker = picker ?? ImagePicker(),
      _reader = reader ?? GroqLabelReader();

  final ImagePicker _picker;
  final GroqLabelReader _reader;

  bool get isSupported => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  bool get isConfigured => _reader.isConfigured;

  /// Returns null if the user cancels. Kept small: Groq caps inline images
  /// at 4 MB once base64-encoded.
  Future<XFile?> pick({required bool camera}) =>
      _picker.pickImage(source: camera ? ImageSource.camera : ImageSource.gallery, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);

  Future<CapturedLabel> read(XFile file) async {
    final bytes = await file.readAsBytes();
    final mime = file.mimeType ?? (file.path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');
    final reading = await _reader.read(bytes, mimeType: mime);
    return CapturedLabel(imagePath: file.path, reading: reading);
  }
}
