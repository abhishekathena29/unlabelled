import 'allergen.dart';
import 'ingredient_db.dart';
import 'ingredient_info.dart';
import 'scan_result.dart';
import 'verdict.dart';

const _crossPhrases = ['may contain', 'traces of', 'facility', 'shared equipment', 'same line', 'also processes'];
const _glutenWords = ['wheat', 'gluten', 'barley', 'rye', 'oat', 'cereal'];

/// Headings that usually follow the ingredient list on a pack. OCR returns the
/// whole pack, so we cut the text at the first of these after "Ingredients".
const _sectionStops = [
  'nutrition',
  'nutritional',
  'storage',
  'store in',
  'best before',
  'use by',
  'manufactured by',
  'mfd',
  'marketed by',
  'packed by',
  'net wt',
  'net weight',
  'net qty',
  'customer care',
  'fssai',
  'mrp',
  'directions',
  'serving suggestion',
];

/// Whole-word match that also accepts simple plurals ("almonds", "oats").
bool _hasWord(String haystack, String needle) => RegExp('(^|[^a-z0-9])${RegExp.escape(needle)}(e?s)?(\$|[^a-z0-9])').hasMatch(haystack);

/// Pulls the ingredient section out of raw OCR text and tidies line breaks.
/// Returns the cleaned full text if no "Ingredients" heading is found.
String extractIngredientSection(String raw) {
  var text = raw.replaceAll('\r', '').replaceAll(RegExp(r'-\n(?=[a-z])'), '');
  final lower = text.toLowerCase();
  final start = RegExp(r'ingredients?\s*[:\-–]?').firstMatch(lower)?.start;
  if (start != null) {
    var end = text.length;
    for (final stop in _sectionStops) {
      final m = RegExp('(^|[^a-z])${RegExp.escape(stop)}([^a-z]|\$)').allMatches(lower).where((m) => m.start > start + 12);
      if (m.isNotEmpty && m.first.start < end) end = m.first.start;
    }
    text = text.substring(start, end);
  }
  return text.replaceAll(RegExp(r'\s*\n\s*'), ' ').replaceAll(RegExp(r'\s{2,}'), ' ').trim();
}

/// Splits an ingredient list on commas/semicolons/full stops that are not
/// inside brackets (and not decimal points, e.g. "1.5%").
List<String> splitIngredients(String raw) {
  var text = raw.replaceAll('\n', ' ').trim();
  final colon = text.toLowerCase().indexOf('ingredient');
  if (colon != -1) {
    final after = text.indexOf(':', colon);
    if (after != -1 && after - colon < 16) text = text.substring(after + 1);
  }
  final parts = <String>[];
  final buf = StringBuffer();
  var depth = 0;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (ch == '(' || ch == '[') depth++;
    if (ch == ')' || ch == ']') depth = depth > 0 ? depth - 1 : 0;
    final isDecimal = ch == '.' && i > 0 && i < text.length - 1 && _isDigit(text[i - 1]) && _isDigit(text[i + 1]);
    if (depth == 0 && (ch == ',' || ch == ';' || (ch == '.' && !isDecimal))) {
      parts.add(buf.toString());
      buf.clear();
    } else {
      buf.write(ch);
    }
  }
  parts.add(buf.toString());
  return parts.map((p) => p.trim().replaceAll(RegExp(r'\s+'), ' ')).where((p) => p.length > 1).toList();
}

bool _isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

const _mayContainInfo = IngredientInfo(
  name: '“May contain” warning',
  aliases: [],
  verdict: Verdict.cross,
  reason: 'Made alongside gluten – traces are possible.',
  explanation: 'Precautionary labels mean the factory also handles wheat or other gluten grains. Even small traces can affect people with celiac disease. Many people choose to avoid these products.',
  otherNames: ['May contain wheat', 'Traces of gluten', 'Made in a facility that processes wheat', 'Shared equipment'],
  foundIn: ['Biscuits', 'Chocolates', 'Namkeen', 'Cereals'],
  tip: 'If unsure, contact the manufacturer and ask about cleaning between batches.',
);

LabelItem classify(String token) {
  final lower = token.toLowerCase();

  if (_crossPhrases.any(lower.contains) && _glutenWords.any(lower.contains)) {
    return LabelItem(text: token, verdict: Verdict.cross, reason: _mayContainInfo.reason, info: _mayContainInfo);
  }

  IngredientInfo? best;
  var bestLen = 0;
  for (final info in ingredientDb) {
    for (final alias in info.aliases) {
      if (alias.length > bestLen && _hasWord(lower, alias)) {
        best = info;
        bestLen = alias.length;
      }
    }
  }
  if (best == null) return LabelItem(text: token, verdict: Verdict.notFlagged);
  return LabelItem(text: token, verdict: best.verdict, info: best);
}

/// Which of the user's lists [lower] (lower-cased text) matches, as
/// key → matched word. Gluten is left to the alias decoder.
Map<String, String> matchPersonal(
  String lower, {
  required Set<String> selectedAllergens,
  List<String> customAllergens = const [],
  List<String> customAvoid = const [],
}) {
  final hits = <String, String>{};
  for (final a in allergens) {
    if (a.id == 'gluten' || !selectedAllergens.contains(a.id)) continue;
    for (final k in a.keywords) {
      if (_hasWord(lower, k)) {
        hits[a.id] = k;
        break;
      }
    }
  }
  for (final word in customAllergens) {
    final w = word.trim().toLowerCase();
    if (w.isNotEmpty && _hasWord(lower, w)) hits['$allergenPrefix$w'] = w;
  }
  for (final word in customAvoid) {
    final w = word.trim().toLowerCase();
    // A word on both lists counts once, as an allergen.
    if (w.isNotEmpty && !hits.containsKey('$allergenPrefix$w') && _hasWord(lower, w)) hits['$customPrefix$w'] = w;
  }
  return hits;
}

ScanResult analyseLabel({
  required String productName,
  required String rawText,
  required Set<String> selectedAllergens,
  List<String> customAvoid = const [],
  List<String> customAllergens = const [],
  String emoji = '🍪',
  int tint = 0xFFE9D9B8,
  ScanSource source = ScanSource.paste,
  String id = '',
  DateTime? scannedAt,
  bool favourite = false,
}) {
  Map<String, String> match(String text) =>
      matchPersonal(text.toLowerCase(), selectedAllergens: selectedAllergens, customAllergens: customAllergens, customAvoid: customAvoid);
  final items = [for (final token in splitIngredients(rawText)) classify(token).withPersonal(match(token).keys.toSet())];
  final others = match(rawText);
  return ScanResult(
    id: id,
    productName: productName,
    rawText: rawText,
    items: items,
    otherAllergens: others,
    selectedAllergens: selectedAllergens,
    customAvoid: customAvoid,
    customAllergens: customAllergens,
    emoji: emoji,
    tint: tint,
    scannedAt: scannedAt ?? DateTime.now(),
    favourite: favourite,
    source: source,
  );
}

extension Reanalyse on ScanResult {
  /// The same label checked against different lists, e.g. the user's
  /// current profile after they marked an ingredient.
  ScanResult withLists({
    required Set<String> selectedAllergens,
    required List<String> customAllergens,
    required List<String> customAvoid,
  }) => analyseLabel(
    id: id,
    productName: productName,
    rawText: rawText,
    selectedAllergens: selectedAllergens,
    customAllergens: customAllergens,
    customAvoid: customAvoid,
    emoji: emoji,
    tint: tint,
    source: source,
    scannedAt: scannedAt,
    favourite: favourite,
  );
}
