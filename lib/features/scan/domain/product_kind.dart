import 'dart:ui';

/// The look of a product's plate – the user picks one when reviewing a label.
class ProductKind {
  const ProductKind(this.label, this.emoji, this.tint);
  final String label;
  final String emoji;
  final Color tint;
}

const productKinds = <ProductKind>[
  ProductKind('Biscuits', '🍪', Color(0xFFE6C48F)),
  ProductKind('Noodles', '🍜', Color(0xFFF0C59A)),
  ProductKind('Snacks', '🍿', Color(0xFFF2DE9C)),
  ProductKind('Cereal', '🥣', Color(0xFFE9D3A9)),
  ProductKind('Bread', '🍞', Color(0xFFDDB27C)),
  ProductKind('Chocolate', '🍫', Color(0xFFB98563)),
  ProductKind('Drink', '🥤', Color(0xFFE7B3A3)),
  ProductKind('Sauce', '🥫', Color(0xFFE59A80)),
  ProductKind('Dairy', '🧀', Color(0xFFF3DE96)),
  ProductKind('Other', '🥗', Color(0xFFB9D59C)),
];
