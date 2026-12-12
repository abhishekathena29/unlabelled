import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// A user-facing reason the label couldn't be read.
class LabelReadException implements Exception {
  const LabelReadException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// What the vision model read off the pack.
class LabelReading {
  const LabelReading({required this.isLabel, required this.productName, required this.ingredients, required this.allergenStatements});

  final bool isLabel;
  final String productName;
  final List<String> ingredients;

  /// Lines like "Contains: milk, soy" or "May contain traces of nuts".
  final List<String> allergenStatements;

  /// The reading as plain label text, ready for the review screen and
  /// [analyseLabel]. Statements go after the list so "may contain" warnings
  /// are still classified.
  String get labelText {
    if (ingredients.isEmpty && allergenStatements.isEmpty) return '';
    final buf = StringBuffer();
    if (ingredients.isNotEmpty) buf.write('Ingredients: ${ingredients.join(', ')}.');
    for (final s in allergenStatements) {
      buf.write(buf.isEmpty ? '' : ' ');
      buf.write(s.endsWith('.') ? s : '$s.');
    }
    return buf.toString();
  }

  /// Parses the model's reply. Tolerates reasoning blocks and code fences
  /// around the JSON object.
  factory LabelReading.fromModelText(String content) {
    final cleaned = content.replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '');
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start == -1 || end <= start) throw const LabelReadException('Couldn’t understand the label. Please try again.');
    final Object? decoded;
    try {
      decoded = jsonDecode(cleaned.substring(start, end + 1));
    } on FormatException {
      throw const LabelReadException('Couldn’t understand the label. Please try again.');
    }
    if (decoded is! Map<String, dynamic>) throw const LabelReadException('Couldn’t understand the label. Please try again.');

    List<String> strings(Object? v) =>
        v is List ? v.whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).toList() : const [];

    final ingredients = strings(decoded['ingredients']);
    return LabelReading(
      isLabel: decoded['is_label'] as bool? ?? ingredients.isNotEmpty,
      productName: (decoded['product_name'] as String?)?.trim() ?? '',
      ingredients: ingredients,
      allergenStatements: strings(decoded['allergen_statements']),
    );
  }
}

/// Reads an ingredient label from a photo with a Groq-hosted vision model.
///
/// Configure at build time:
///   flutter run --dart-define=GROQ_API_KEY=gsk_... [--dart-define=GROQ_MODEL=...]
///
/// NOTE: a key compiled into the app can be extracted from the binary. Fine
/// for development; move this call behind a backend before release.
class GroqLabelReader {
  GroqLabelReader({http.Client? client}) : _client = client ?? http.Client();

  static const _apiKey = String.fromEnvironment('GROQ_API_KEY');
  static const _model = String.fromEnvironment('GROQ_MODEL', defaultValue: 'qwen/qwen3.8-27b');
  static final _endpoint = Uri.parse('https://api.groq.com/openai/v1/chat/completions');

  final http.Client _client;

  bool get isConfigured => _apiKey.isNotEmpty;

  static const _prompt = '''
You read photos of packaged-food labels. Transcribe exactly what is printed. Never guess, translate or add ingredients.
Reply with ONLY this JSON object, no other text:
{"is_label": true, "product_name": "string or null", "ingredients": ["string"], "allergen_statements": ["string"]}
Rules:
- ingredients: every item of the ingredients list in printed order. Keep sub-ingredients in brackets with their parent and keep percentages, e.g. "Emulsifier (E471, soy lecithin)", "Wheat flour (62%)".
- allergen_statements: allergen lines copied verbatim, e.g. "Contains: milk, soy", "May contain traces of nuts". Empty list if none.
- product_name: the product name if clearly printed, otherwise null.
- If the photo has no readable ingredients list, set is_label to false and ingredients to [].''';

  Future<LabelReading> read(Uint8List image, {String mimeType = 'image/jpeg'}) async {
    if (!isConfigured) {
      throw const LabelReadException('Photo scanning isn’t set up yet (missing Groq API key). Paste the ingredients instead.');
    }
    final body = jsonEncode({
      'model': _model,
      'temperature': 0,
      'max_completion_tokens': 2048,
      'messages': [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': _prompt},
            {
              'type': 'image_url',
              'image_url': {'url': 'data:$mimeType;base64,${base64Encode(image)}'},
            },
          ],
        },
      ],
    });

    final http.Response res;
    try {
      res = await _client
          .post(_endpoint, headers: {'Authorization': 'Bearer $_apiKey', 'Content-Type': 'application/json'}, body: body)
          .timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw const LabelReadException('Reading the label took too long. Check your connection and try again.');
    } on SocketException {
      throw const LabelReadException('You’re offline. Connect to the internet, or type the ingredients in.');
    } on http.ClientException {
      throw const LabelReadException('Couldn’t reach the label reader. Please try again.');
    }

    if (res.statusCode != 200) {
      debugPrint('Groq error ${res.statusCode}: ${res.body}');
      throw LabelReadException(switch (res.statusCode) {
        401 || 403 => 'The Groq API key was rejected. Check GROQ_API_KEY.',
        404 => 'The label-reading model isn’t available. Check GROQ_MODEL.',
        413 => 'That photo is too large. Try again a little further away.',
        429 => 'Too many scans right now. Wait a moment and try again.',
        _ => 'The label reader had a problem (${res.statusCode}). Please try again.',
      });
    }

    final content = (jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>)['choices']?[0]?['message']?['content'];
    if (content is! String) throw const LabelReadException('Couldn’t understand the label. Please try again.');
    return LabelReading.fromModelText(content);
  }
}
