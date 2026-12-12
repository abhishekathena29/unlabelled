import '../domain/product_kind.dart';

class SampleLabel {
  const SampleLabel(this.name, this.text, this.kind);
  final String name;
  final String text;
  final ProductKind kind;
}

/// Real-world style labels for trying the decoder without a pack in hand.
final sampleLabels = <SampleLabel>[
  SampleLabel(
    'Golden Crunch Biscuits',
    'Ingredients: Rice flour, sugar, palm oil, modified starch, natural flavour, salt, emulsifier (E471), barley malt extract, raising agent (E500), xanthan gum.',
    productKinds[0],
  ),
  SampleLabel(
    'Masala Instant Noodles',
    'Ingredients: Refined wheat flour (maida), palm oil, salt, hydrolysed vegetable protein, compounded asafoetida, spices and condiments, maltodextrin, caramel colour, guar gum.',
    productKinds[1],
  ),
  SampleLabel(
    'Ragi Choco Cookies',
    'Ingredients: Ragi flour, jaggery, cocoa solids, butter, maltodextrin, caramel colour, baking soda, salt. May contain traces of wheat.',
    productKinds[5],
  ),
  SampleLabel(
    'Jowar Puffs – Peri Peri',
    'Ingredients: Jowar, rice bran oil, chilli powder, salt, garlic powder, citric acid, xanthan gum.',
    productKinds[2],
  ),
];
