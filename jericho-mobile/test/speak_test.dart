import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/audio/speak.dart';

void main() {
  test('découpe une méditation en phrases et paragraphes', () {
    expect(sentences('Dieu est fidèle. Il te garde !\n\nRepose-toi : il veille…  Amen'), [
      'Dieu est fidèle.',
      'Il te garde !',
      'Repose-toi :',
      'il veille…',
      'Amen',
    ]);
  });

  test('texte vide : rien à lire', () {
    expect(sentences('  \n '), isEmpty);
  });
}
