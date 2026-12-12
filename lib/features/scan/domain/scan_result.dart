import 'allergen.dart';
import 'ingredient_info.dart';
import 'verdict.dart';

enum ScanSource { camera, gallery, paste, sample }

/// One ingredient as it appeared on the label, and what we matched it to.
class LabelItem {
  const LabelItem({required this.text, required this.verdict, this.info, this.reason, this.personal = const {}});

  final String text;
  final Verdict verdict;
  final IngredientInfo? info;
  final String? reason;

  /// Keys from the user's lists that this ingredient matches: allergen ids,
  /// `allergen:word` or `custom:word` (see [avoidName]).
  final Set<String> personal;

  LabelItem withPersonal(Set<String> keys) => LabelItem(text: text, verdict: verdict, info: info, reason: reason, personal: keys);

  /// The strongest way this ingredient is on the user's own lists.
  IngredientMark get personalMark {
    if (personal.isEmpty) return IngredientMark.none;
    return personal.any((k) => markForKey(k) == IngredientMark.allergen) ? IngredientMark.allergen : IngredientMark.avoid;
  }

  String get displayReason => reason ?? info?.reason ?? 'Not on our gluten alias list.';
}

/// A decoded label. Only the inputs (name, raw text, avoid list, look) are
/// persisted – the items are re-derived on load so stored scans benefit from
/// improvements to the ingredient database.
class ScanResult {
  const ScanResult({
    this.id = '',
    required this.productName,
    required this.rawText,
    required this.items,
    required this.otherAllergens,
    required this.selectedAllergens,
    this.customAvoid = const [],
    this.customAllergens = const [],
    required this.emoji,
    required this.tint,
    required this.scannedAt,
    this.favourite = false,
    this.source = ScanSource.paste,
  });

  final String id;
  final String productName;
  final String rawText;
  final List<LabelItem> items;

  /// Allergen id (or `allergen:word` / `custom:word`) → matched ingredient text.
  final Map<String, String> otherAllergens;
  final Set<String> selectedAllergens;
  final List<String> customAvoid;
  final List<String> customAllergens;
  final String emoji;

  /// ARGB colour value used to tint the product's plate.
  final int tint;
  final DateTime scannedAt;
  final bool favourite;
  final ScanSource source;

  ScanResult copyWith({String? id, bool? favourite}) => ScanResult(
    id: id ?? this.id,
    productName: productName,
    rawText: rawText,
    items: items,
    otherAllergens: otherAllergens,
    selectedAllergens: selectedAllergens,
    customAvoid: customAvoid,
    customAllergens: customAllergens,
    emoji: emoji,
    tint: tint,
    scannedAt: scannedAt,
    favourite: favourite ?? this.favourite,
    source: source,
  );

  List<LabelItem> byVerdict(Verdict v) => items.where((i) => i.verdict == v).toList();

  List<LabelItem> get flags => [...byVerdict(Verdict.contains), ...byVerdict(Verdict.hidden), ...byVerdict(Verdict.cross)];

  /// The overall gluten status follows the most serious flag on the label.
  Verdict get overall {
    for (final v in [Verdict.contains, Verdict.hidden, Verdict.cross]) {
      if (items.any((i) => i.verdict == v)) return v;
    }
    return Verdict.notFlagged;
  }

  bool get hasOtherAllergen => otherAllergens.isNotEmpty;

  /// Hits on the user's allergens (built-in or their own words).
  List<String> get allergenHits => otherAllergens.keys.where((k) => markForKey(k) == IngredientMark.allergen).toList();

  /// Hits on the user's avoid-words.
  List<String> get avoidHits => otherAllergens.keys.where((k) => markForKey(k) == IngredientMark.avoid).toList();

  String get statusLabel {
    if (overall == Verdict.contains) return 'Contains gluten';
    if (allergenHits.isNotEmpty) return 'Contains ${avoidName(allergenHits.first).toLowerCase()}';
    if (avoidHits.isNotEmpty) return 'Has ${avoidName(avoidHits.first).toLowerCase()}';
    if (overall == Verdict.hidden || overall == Verdict.cross) return 'Check before eating';
    return 'Safe for you';
  }

  /// Collapses everything into three buckets: safe, check, or avoid.
  /// Allergens mean avoid; avoid-words mean check.
  Verdict get statusVerdict {
    if (overall == Verdict.contains || allergenHits.isNotEmpty) return Verdict.contains;
    if (overall == Verdict.notFlagged && avoidHits.isEmpty) return Verdict.notFlagged;
    return Verdict.hidden;
  }
}
