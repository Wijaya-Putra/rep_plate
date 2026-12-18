import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/format.dart';

void main() {
  test('formatMmss shows m:ss, minutes unbounded', () {
    expect(formatMmss(const Duration(seconds: 90)), '1:30');
    expect(formatMmss(Duration.zero), '0:00');
    expect(formatMmss(const Duration(seconds: 5)), '0:05');
    expect(formatMmss(const Duration(minutes: 75, seconds: 9)), '75:09');
  });

  test('parseMmss reads m:ss', () {
    expect(parseMmss('1:45'), const Duration(seconds: 105));
    expect(parseMmss(' 75:09 '), const Duration(minutes: 75, seconds: 9));
    expect(parseMmss('0:30'), const Duration(seconds: 30));
  });

  test('parseMmss refuses bad input', () {
    for (final bad in ['', 'abc', '1:', ':30', '1:60', '1:5', '1:2:3', '-1:30', '1.5:00']) {
      expect(parseMmss(bad), isNull, reason: bad);
    }
    expect(parseMmss('0:00'), isNull);
    expect(parseMmss('0:00', allowZero: true), Duration.zero);
  });
}
