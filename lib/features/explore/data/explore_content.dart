import 'dart:ui';

class Alternative {
  const Alternative(this.name, this.tags, this.rating, this.reviews, this.emoji, this.tint, {this.millet = false});

  final String name;
  final String tags;
  final double rating;
  final int reviews;
  final String emoji;
  final Color tint;
  final bool millet;
}

const alternatives = <Alternative>[
  Alternative('Ragi Choco Chip Cookies', 'Naturally gluten free · Millet', 4.6, 412, '🍪', Color(0xFFC79A78), millet: true),
  Alternative('Jowar Digestive Biscuits', 'Gluten free · No maida', 4.5, 238, '🍘', Color(0xFFE6C48F), millet: true),
  Alternative('Gluten Free Oat Biscuits', 'Certified GF oats · Dairy free', 4.8, 320, '🥠', Color(0xFFE9CF98)),
  Alternative('Rice & Corn Crackers', 'Gluten free · Baked', 4.4, 205, '🍙', Color(0xFFF1E3BF)),
  Alternative('Bajra Khakhra – Methi', 'Naturally gluten free · Millet', 4.4, 156, '🫓', Color(0xFFD9BA84), millet: true),
  Alternative('Foxtail Millet Noodles', 'Gluten free · Millet', 4.3, 98, '🍜', Color(0xFFF0C59A), millet: true),
  Alternative('Besan Sev Namkeen', 'Chickpea flour · Check hing', 4.2, 340, '🥨', Color(0xFFF2D58E)),
  Alternative('Makhana – Peri Peri', 'Naturally gluten free · Roasted', 4.7, 512, '🍿', Color(0xFFF3E6C4)),
];

class Millet {
  const Millet(this.name, this.aka, this.benefit, this.uses, this.emoji, this.tint);
  final String name;
  final String aka;
  final String benefit;
  final List<String> uses;
  final String emoji;
  final Color tint;
}

const millets = <Millet>[
  Millet('Ragi', 'Finger millet · Nachni', 'Richest plant source of calcium among grains.', ['Dosa', 'Porridge', 'Laddoo', 'Cookies'], '🟤', Color(0xFFC79A78)),
  Millet('Jowar', 'Sorghum · Cholam', 'High in fibre and protein; keeps you full.', ['Roti', 'Puffs', 'Upma', 'Flakes'], '🌾', Color(0xFFE6C48F)),
  Millet('Bajra', 'Pearl millet · Kambu', 'Iron-rich and drought-hardy – grown across India.', ['Roti', 'Khichdi', 'Khakhra'], '🫓', Color(0xFFB9B27E)),
];

const milletMyths = <(String, String)>[
  ('“Millets are poor people’s food.”', 'They’re ancient, nutrient-dense grains now served in top restaurants.'),
  ('“Gluten-free food tastes worse.”', 'Blindfolded, 74% preferred gluten-free cake on texture and 72% on density.'),
  ('“Gluten-free means expensive imports.”', 'India already grows millets at scale – they’re often cheaper than wheat products.'),
];
