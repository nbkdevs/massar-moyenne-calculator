import 'package:massar_moyenne/massar_moyenne.dart';
import 'package:test/test.dart';

void main() {
  test('averages', () {
    expect(subjectAverage([12, 15.5, 9]), 12.17);
    expect(weightedAverage(const [Subject(14, 7), Subject(12.5, 5), Subject(9, 3), Subject(16, 2)]), 12.91);
    expect(yearAverage(11.25, 13.5), 12.38);
    expect(bacAverage(11, 13.5, 15), 12.63);
  });
  test('required national', () {
    var r = requiredNational(10, 8.5, 12);
    expect([r.value, r.status], [9.75, Status.reachable]);
    expect(requiredNational(12, 16, 17).value, 7.5);
    expect(requiredNational(10, 19, 20).value, 0.5);
    expect(requiredNational(8, 20, 20).status, Status.secured);
    r = requiredNational(18, 10, 10);
    expect([r.value, r.status], [26, Status.impossible]);
  });
  test('mentions', () {
    expect(mention(9.99).key, 'ajourne');
    expect(mention(12).key, 'assez_bien');
    expect(mention(16).ar, 'حسن جدا');
  });
  test('massar code', () {
    final c = checkMassarCode(' g123456789@taalim.ma ');
    expect([c.normalized, c.valid, c.problems], ['G123456789', true, ['has_spaces', 'has_domain', 'lowercase']]);
    expect(checkMassarCode('G12345').problems, ['wrong_length']);
    expect(checkMassarCode('1234567890').valid, isFalse);
    expect(checkMassarCode('').problems, ['empty']);
  });
  test('calendar', () {
    final b = nextBreak('2026-12-07')!;
    expect([b.entry.key, b.current], ['break-2', true]);
    expect(nextBreak('2026-12-14')!.entry.key, 'new-year');
    expect(nextBreak('2027-06-01'), isNull);
  });
  test('errors', () {
    expect(() => subjectAverage([]), throwsA(isA<MoyenneError>()));
    expect(() => subjectAverage([21]), throwsA(isA<MoyenneError>()));
    expect(() => weightedAverage(const [Subject(10, 0)]), throwsA(isA<MoyenneError>()));
    expect(() => bacAverage(double.nan, 1, 1), throwsA(isA<MoyenneError>()));
  });
}
