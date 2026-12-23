import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/bible/presentation/search_screen.dart';

void main() {
  test('surligne les mots qui commencent par le terme, sans tenir compte des accents', () {
    final parts = highlightParts("L'Éternel est ma victoire, victorieux", searchTerms('eternel victoire'));
    expect(parts.where((p) => p.$2).map((p) => p.$1), ['Éternel', 'victoire']);
    expect(parts.map((p) => p.$1).join(), "L'Éternel est ma victoire, victorieux");
  });

  test('un préfixe marque le mot entier', () {
    final parts = highlightParts('Les murailles tombèrent', searchTerms('mura'));
    expect(parts, [('Les ', false), ('murailles', true), (' tombèrent', false)]);
  });
}
