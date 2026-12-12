import 'dart:ui';

/// An allergen a user can choose to avoid, with simple keyword detection.
/// Gluten is special: it is decoded by the full alias list, not keywords.
class Allergen {
  const Allergen(this.id, this.name, this.emoji, this.tint, this.keywords, {this.subtitle});

  final String id;
  final String name;
  final String? subtitle;
  final String emoji;
  final Color tint;
  final List<String> keywords;
}

const allergens = <Allergen>[
  Allergen('gluten', 'Gluten', '🌾', Color(0xFFE9D59A), [], subtitle: 'Celiac'),
  Allergen('dairy', 'Dairy', '🥛', Color(0xFFD7E4EE), [
    'milk',
    'whey',
    'casein',
    'butter',
    'ghee',
    'cheese',
    'cream',
    'lactose',
    'curd',
    'paneer',
    'milk solids',
    'khoa',
    'khoya',
  ]),
  Allergen('nuts', 'Nuts', '🥜', Color(0xFFE8C9A0), [
    'almond',
    'cashew',
    'peanut',
    'groundnut',
    'hazelnut',
    'walnut',
    'pistachio',
    'nuts',
    'kaju',
    'badam',
  ]),
  Allergen('soy', 'Soy', '🫘', Color(0xFFD8DFA8), ['soy', 'soya', 'soy lecithin', 'tofu', 'edamame']),
  Allergen('egg', 'Egg', '🥚', Color(0xFFF2E1B0), ['egg', 'albumin', 'mayonnaise', 'ovalbumin']),
  Allergen('shellfish', 'Shellfish', '🦐', Color(0xFFF2C6B4), ['shrimp', 'prawn', 'crab', 'lobster', 'shellfish']),
  Allergen('sesame', 'Sesame', '🥯', Color(0xFFEAD7B0), ['sesame', 'til', 'tahini', 'gingelly']),
  Allergen('fish', 'Fish', '🐟', Color(0xFFC9DCE6), ['fish', 'anchovy', 'tuna', 'salmon', 'sardine']),
];

/// Custom avoid-words are stored with this prefix in result maps so they can
/// share a namespace with allergen ids.
const customPrefix = 'custom:';

/// The user's own allergen words (marked from a scan) use this prefix.
const allergenPrefix = 'allergen:';

/// How the user has marked an ingredient. Allergens are serious (red);
/// avoid-words are preferences (amber).
enum IngredientMark { allergen, avoid, none }

/// Avoid-words are the only soft match; built-in allergens and the user's
/// own allergen words both count as allergens.
IngredientMark markForKey(String key) => key.startsWith(customPrefix) ? IngredientMark.avoid : IngredientMark.allergen;

/// Lower-cases an ingredient as printed and drops brackets, percentages and
/// "contains:" prefixes so it can be saved as a word to look for,
/// e.g. "Palm Oil (12.5%)" → "palm oil".
String cleanIngredientName(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'\([^)]*\)|\[[^\]]*\]'), ' ')
    .replaceAll(RegExp(r'\d+(\.\d+)?\s*%'), ' ')
    .replaceAll(RegExp(r'^\s*(ingredients?|contains|may contain( traces of)?)\s*:?\s*'), '')
    .replaceAll(RegExp(r'[^a-z0-9\s\-]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

Allergen? allergenById(String id) {
  for (final a in allergens) {
    if (a.id == id) return a;
  }
  return null;
}

/// Human name for an allergen id or a `custom:` avoid-word.
String avoidName(String id) {
  if (id.startsWith(customPrefix)) return id.substring(customPrefix.length);
  if (id.startsWith(allergenPrefix)) return id.substring(allergenPrefix.length);
  return allergenById(id)?.name ?? id;
}
