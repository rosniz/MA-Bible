import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/support/support_screen.dart';

void main() {
  test('numéro camerounais lisible', () {
    expect(formatCameroonNumber('695538075'), '6 95 53 80 75');
    expect(formatCameroonNumber('12345'), '12345');
  });
}
