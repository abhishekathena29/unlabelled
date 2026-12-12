import 'package:flutter_test/flutter_test.dart';
import 'package:unlablled/features/profile/domain/user_profile.dart';
import 'package:unlablled/features/scan/data/groq_label_reader.dart';
import 'package:unlablled/features/scan/domain/allergen.dart';
import 'package:unlablled/features/scan/domain/label_analyser.dart';
import 'package:unlablled/features/scan/domain/verdict.dart';

void main() {
  group('classify', () {
    test('longest alias wins', () {
      expect(classify('maltodextrin').verdict, Verdict.usuallyFine);
      expect(classify('barley malt extract').verdict, Verdict.contains);
      expect(classify('buckwheat flour').verdict, Verdict.notFlagged);
      expect(classify('modified maize starch').verdict, Verdict.usuallyFine);
      expect(classify('modified starch').verdict, Verdict.hidden);
    });

    test('cross-contamination warnings', () {
      expect(classify('May contain traces of wheat').verdict, Verdict.cross);
      expect(classify('May contain nuts').verdict, Verdict.notFlagged);
    });
  });

  group('splitIngredients', () {
    test('splits on commas outside brackets', () {
      expect(splitIngredients('Ingredients: Rice flour, emulsifier (E471, E322), salt.'), ['Rice flour', 'emulsifier (E471, E322)', 'salt']);
    });

    test('keeps decimal percentages intact', () {
      expect(splitIngredients('Ragi (12.5%), salt'), ['Ragi (12.5%)', 'salt']);
      expect(splitIngredients('Cocoa 2.5%, sugar'), ['Cocoa 2.5%', 'sugar']);
    });
  });

  group('extractIngredientSection', () {
    test('cuts OCR text to the ingredient block', () {
      const ocr = 'CRUNCHY BITES\nNet Wt 200g\nINGREDIENTS: Rice flour, sugar,\nbarley malt extract, salt.\nNUTRITIONAL INFORMATION\nEnergy 450 kcal\nMfd by Foods Ltd';
      final section = extractIngredientSection(ocr);
      expect(section, startsWith('INGREDIENTS:'));
      expect(section, contains('barley malt extract'));
      expect(section.toLowerCase(), isNot(contains('nutritional')));
      expect(section, isNot(contains('\n')));
    });

    test('joins words hyphenated across lines', () {
      expect(extractIngredientSection('Ingredients: modi-\nfied starch'), 'Ingredients: modified starch');
    });

    test('returns tidy full text when there is no heading', () {
      expect(extractIngredientSection('rice,\n salt'), 'rice, salt');
    });
  });

  group('analyseLabel', () {
    test('overall verdict and other allergens', () {
      final r = analyseLabel(productName: 'Test', rawText: 'Rice flour, sugar, milk solids, barley malt extract', selectedAllergens: {'gluten', 'dairy'});
      expect(r.overall, Verdict.contains);
      expect(r.otherAllergens.keys, ['dairy']);
      expect(r.statusVerdict, Verdict.contains);
    });

    test('plurals still match', () {
      final r = analyseLabel(productName: 'Bar', rawText: 'honey, almonds', selectedAllergens: {'gluten', 'nuts'});
      expect(r.otherAllergens.keys, ['nuts']);
      expect(r.statusLabel, 'Contains nuts');
    });

    test('custom avoid words are flagged as check', () {
      final r = analyseLabel(productName: 'Chips', rawText: 'Potato, palm oil, salt', selectedAllergens: {'gluten'}, customAvoid: ['palm oil']);
      expect(r.otherAllergens.keys, ['custom:palm oil']);
      expect(r.statusLabel, 'Has palm oil');
      expect(r.statusVerdict, Verdict.hidden);
      expect(r.items[1].personalMark, IngredientMark.avoid);
      expect(r.items[0].personalMark, IngredientMark.none);
    });

    test('own allergen words are flagged as avoid and beat avoid-words', () {
      final r = analyseLabel(
        productName: 'Bar',
        rawText: 'Oats, lupin flour, honey',
        selectedAllergens: {'gluten'},
        customAllergens: ['lupin'],
        customAvoid: ['lupin', 'honey'],
      );
      expect(r.allergenHits, ['allergen:lupin']);
      expect(r.avoidHits, ['custom:honey']);
      expect(r.statusLabel, 'Contains lupin');
      expect(r.statusVerdict, Verdict.contains);
      expect(r.items[1].personalMark, IngredientMark.allergen);
      expect(r.items[2].personalMark, IngredientMark.avoid);
    });

    test('built-in allergens are flagged per ingredient', () {
      final r = analyseLabel(productName: 'Bar', rawText: 'Rice, whey powder', selectedAllergens: {'gluten', 'dairy'});
      expect(r.items[1].personal, {'dairy'});
      expect(r.statusVerdict, Verdict.contains);
    });

    test('withLists re-checks against new lists', () {
      final r = analyseLabel(productName: 'Puffs', rawText: 'Jowar, salt', selectedAllergens: {'gluten'}, id: 'x');
      final again = r.withLists(selectedAllergens: {'gluten'}, customAllergens: ['jowar'], customAvoid: []);
      expect(again.id, 'x');
      expect(again.statusLabel, 'Contains jowar');
    });

    test('safe label', () {
      final r = analyseLabel(productName: 'Puffs', rawText: 'Jowar, rice bran oil, salt', selectedAllergens: {'gluten'});
      expect(r.statusVerdict, Verdict.notFlagged);
      expect(r.statusLabel, 'Safe for you');
    });
  });

  test('UserProfile.fromMap tolerates missing fields', () {
    final p = UserProfile.fromMap('u1', {'name': 'Ann', 'avoid': ['gluten', 'dairy']});
    expect(p.name, 'Ann');
    expect(p.avoid, {'gluten', 'dairy'});
    expect(p.onboardingComplete, isFalse);
    expect(p.customAvoid, isEmpty);
  });

  group('cleanIngredientName', () {
    test('drops brackets, percentages and prefixes', () {
      expect(cleanIngredientName('Palm Oil (12.5%)'), 'palm oil');
      expect(cleanIngredientName('Contains: Milk'), 'milk');
      expect(cleanIngredientName('Wheat flour 62%'), 'wheat flour');
    });
  });

  group('LabelReading.fromModelText', () {
    test('parses JSON wrapped in reasoning and fences', () {
      final r = LabelReading.fromModelText(
        '<think>looking…</think>```json\n{"is_label": true, "product_name": "Crunchy Bites", '
        '"ingredients": ["Rice flour", "Emulsifier (E471, soy lecithin)"], "allergen_statements": ["May contain traces of wheat"]}\n```',
      );
      expect(r.isLabel, isTrue);
      expect(r.productName, 'Crunchy Bites');
      expect(r.labelText, 'Ingredients: Rice flour, Emulsifier (E471, soy lecithin). May contain traces of wheat.');
      final scan = analyseLabel(productName: r.productName, rawText: r.labelText, selectedAllergens: {'gluten', 'soy'});
      expect(scan.items.map((i) => i.text), ['Rice flour', 'Emulsifier (E471, soy lecithin)', 'May contain traces of wheat']);
      expect(scan.overall, Verdict.cross);
      expect(scan.otherAllergens.keys, ['soy']);
    });

    test('handles a photo that is not a label', () {
      final r = LabelReading.fromModelText('{"is_label": false, "product_name": null, "ingredients": [], "allergen_statements": []}');
      expect(r.isLabel, isFalse);
      expect(r.labelText, '');
    });

    test('throws a friendly error on garbage', () {
      expect(() => LabelReading.fromModelText('sorry, I cannot help'), throwsA(isA<LabelReadException>()));
    });
  });
}
