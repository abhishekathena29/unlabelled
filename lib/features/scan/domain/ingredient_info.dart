import 'verdict.dart';

class IngredientInfo {
  const IngredientInfo({
    required this.name,
    required this.aliases,
    required this.verdict,
    required this.reason,
    this.explanation,
    this.otherNames = const [],
    this.foundIn = const [],
    this.tip,
  });

  final String name;

  /// Lower-case phrases matched on word boundaries.
  final List<String> aliases;
  final Verdict verdict;

  /// One-line plain-English reason shown next to the flag.
  final String reason;
  final String? explanation;
  final List<String> otherNames;
  final List<String> foundIn;
  final String? tip;
}
