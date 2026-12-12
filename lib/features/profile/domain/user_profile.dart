/// Firestore document `users/{uid}`.
class UserProfile {
  const UserProfile({
    required this.uid,
    this.name = '',
    this.email = '',
    this.condition = '',
    this.avoid = const {'gluten'},
    this.customAvoid = const [],
    this.customAllergens = const [],
    this.notifications = true,
    this.onboardingComplete = false,
    this.favouriteAlternatives = const {},
    this.challengeBest = 0,
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String condition;
  final Set<String> avoid;

  /// Free-text ingredients the user also wants flagged (e.g. "palm oil").
  final List<String> customAvoid;

  /// Free-text ingredients the user is allergic to, usually marked from a
  /// scan (e.g. "lupin"). Flagged more strongly than [customAvoid].
  final List<String> customAllergens;
  final bool notifications;
  final bool onboardingComplete;
  final Set<String> favouriteAlternatives;
  final int challengeBest;
  final DateTime? createdAt;

  factory UserProfile.fromMap(String uid, Map<String, dynamic> m) => UserProfile(
    uid: uid,
    name: m['name'] as String? ?? '',
    email: m['email'] as String? ?? '',
    condition: m['condition'] as String? ?? '',
    avoid: {
      ...(m['avoid'] as List? ?? const ['gluten']).cast<String>(),
    },
    customAvoid: [...(m['customAvoid'] as List? ?? const []).cast<String>()],
    customAllergens: [...(m['customAllergens'] as List? ?? const []).cast<String>()],
    notifications: m['notifications'] as bool? ?? true,
    onboardingComplete: m['onboardingComplete'] as bool? ?? false,
    favouriteAlternatives: {...(m['favouriteAlternatives'] as List? ?? const []).cast<String>()},
    challengeBest: (m['challengeBest'] as num?)?.toInt() ?? 0,
    createdAt: _toDate(m['createdAt']),
  );

  static DateTime? _toDate(Object? v) {
    if (v == null) return null;
    try {
      return (v as dynamic).toDate() as DateTime;
    } catch (_) {
      return null;
    }
  }
}

class HealthCondition {
  const HealthCondition(this.label, this.emoji, this.description);
  final String label;
  final String emoji;
  final String description;
}

const healthConditions = <HealthCondition>[
  HealthCondition('Celiac disease', '🌾', 'Strictly gluten-free, every meal'),
  HealthCondition('Gluten sensitivity', '🌿', 'Gluten makes me feel unwell'),
  HealthCondition('Wheat allergy', '🍞', 'Wheat specifically is the problem'),
  HealthCondition('Other food allergies', '🥜', 'Dairy, nuts, soy and more'),
  HealthCondition('Cooking for someone', '👩‍🍳', 'Shopping for family or friends'),
  HealthCondition('Just curious', '🔍', 'Learning to read labels'),
];
