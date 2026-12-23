import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/share/share_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final long = List.filled(40, 'Car Dieu a tant aimé le monde').join(' ');

  for (final format in ShareFormat.values) {
    for (final content in [
      const ShareContent(eyebrow: 'Verset du jour', body: 'Fortifie-toi et prends courage.', reference: 'Josué 1:9'),
      ShareContent(eyebrow: 'La Parole', body: long, reference: 'Jean 3:16-21'),
      const ShareContent(
        eyebrow: 'Victoire',
        headline: '21 jours de combat',
        body: 'La muraille est tombée. À Dieu soit la gloire !',
        reference: 'Libération de ma famille',
        wall: (stones: 21, seed: 3),
      ),
    ]) {
      testWidgets('carte ${format.name} sans débordement (${content.body.length} car.)', (tester) async {
        await tester.pumpWidget(MaterialApp(
          home: Center(child: FittedBox(child: ShareCard(content: content, format: format))),
        ));
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(ShareCard)), format.size);
      });
    }
  }
}
