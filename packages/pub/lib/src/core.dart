const int _max = 2000;

/// Thrown for invalid input.
class MoyenneError implements Exception {
  final String message;
  MoyenneError(this.message);
  @override
  String toString() => message;
}

int _hundredths(num x, String what) {
  if (!x.isFinite) throw MoyenneError('$what must be a finite number');
  return (x * 100 + 0.5 + 1e-9).floor();
}

int _grade(num x) {
  final g = _hundredths(x, 'grade');
  if (g < 0 || g > _max) throw MoyenneError('grade must be between 0 and 20');
  return g;
}

int _coef(num x) {
  final c = _hundredths(x, 'coefficient');
  if (c <= 0) throw MoyenneError('coefficient must be greater than 0');
  return c;
}

int _divHalfUp(int n, int d) => ((2 * n + d) / (2 * d)).floor();
int _divCeil(int n, int d) => n <= 0 ? -((-n) ~/ d) : (n + d - 1) ~/ d;
double _out(int h) => h / 100;

/// Parses "14,5" or "14.5".
num parseGrade(String s) {
  final v = num.tryParse(s.trim().replaceAll(',', '.'));
  if (v == null) throw MoyenneError('not a number: $s');
  return v;
}

/// Mean of one subject's tests.
double subjectAverage(List<num> marks) {
  if (marks.isEmpty) throw MoyenneError('at least one mark is required');
  var s = 0;
  for (final m in marks) {
    s += _grade(m);
  }
  return _out(_divHalfUp(s, marks.length));
}

/// One subject with a coefficient.
class Subject {
  final num grade;
  final num coef;
  const Subject(this.grade, this.coef);
}

/// Weighted average of subjects.
double weightedAverage(List<Subject> items) {
  if (items.isEmpty) throw MoyenneError('at least one subject is required');
  var num0 = 0, den = 0;
  for (final it in items) {
    final g = _grade(it.grade), c = _coef(it.coef);
    num0 += g * c;
    den += c;
  }
  return _out(_divHalfUp(num0, den));
}

/// Annual average of two semesters.
double yearAverage(num s1, num s2) => _out(_divHalfUp(_grade(s1) + _grade(s2), 2));

/// Bac average: 50% national + 25% regional + 25% continuous assessment.
double bacAverage(num national, num regional, num continuous) =>
    _out(_divHalfUp(2 * _grade(national) + _grade(regional) + _grade(continuous), 4));

enum Status { secured, reachable, impossible }

class Required {
  final double value;
  final Status status;
  const Required(this.value, this.status);
}

/// Smallest national-exam average that reaches [target] (default 10).
Required requiredNational(num? target, num regional, num continuous) {
  final n = _divCeil(4 * _grade(target ?? 10) - _grade(regional) - _grade(continuous), 2);
  if (n <= 0) return const Required(0, Status.secured);
  return Required(_out(n), n > _max ? Status.impossible : Status.reachable);
}

class Mention {
  final String key;
  final int min;
  final String fr, ar, en;
  const Mention(this.key, this.min, this.fr, this.ar, this.en);
}

const mentions = <Mention>[
  Mention('ajourne', 0, 'Non admis', 'غير ناجح', 'Not passed'),
  Mention('passable', 10, 'Passable', 'مقبول', 'Pass'),
  Mention('assez_bien', 12, 'Assez bien', 'مستحسن', 'Fairly good'),
  Mention('bien', 14, 'Bien', 'حسن', 'Good'),
  Mention('tres_bien', 16, 'Très bien', 'حسن جدا', 'Very good'),
];

/// Mention for an average.
Mention mention(num average) {
  final g = _grade(average);
  return mentions.lastWhere((m) => g >= m.min * 100);
}

final _domain = RegExp(r'@taalim\.ma$', caseSensitive: false);
final _ws = RegExp(r'\s+');

/// Trim, drop whitespace and a trailing @taalim.ma, upper-case.
String normalizeMassarCode(String text) => text.replaceAll(_ws, '').replaceFirst(_domain, '').toUpperCase();

class CodeCheck {
  final String normalized;
  final bool valid;
  final List<String> problems;
  const CodeCheck(this.normalized, this.valid, this.problems);
}

/// Offline format check: one Latin letter followed by 9 digits. Cannot tell whether a code exists.
CodeCheck checkMassarCode(String text) {
  final normalized = normalizeMassarCode(text);
  if (normalized.isEmpty) return const CodeCheck('', false, ['empty']);
  final p = <String>[];
  if (RegExp(r'\s').hasMatch(text)) p.add('has_spaces');
  if (RegExp(r'@taalim\.ma\s*$', caseSensitive: false).hasMatch(text.trim())) p.add('has_domain');
  final bare = text.replaceAll(_ws, '').replaceFirst(_domain, '');
  if (bare != bare.toUpperCase()) p.add('lowercase');
  if (!RegExp(r'^[A-Z]').hasMatch(normalized)) p.add('first_not_letter');
  if (normalized.length != 10) p.add('wrong_length');
  if (RegExp(r'[^0-9]').hasMatch(normalized.substring(1))) p.add('non_digit');
  return CodeCheck(normalized, RegExp(r'^[A-Z][0-9]{9}$').hasMatch(normalized), p);
}

class CalendarEntry {
  final String key, type, start, end, ar, fr;
  const CalendarEntry(this.key, this.type, this.start, this.end, this.ar, this.fr);
}

/// School breaks and national holidays 2026-2027.
const calendar = <CalendarEntry>[
  CalendarEntry('break-1', 'break', '2026-10-18', '2026-10-25', 'الفترة البينية الأولى', '1ère période de vacances'),
  CalendarEntry('unity-day', 'holiday', '2026-10-31', '2026-10-31', 'عيد الوحدة', "Fête de l'Unité"),
  CalendarEntry('green-march', 'holiday', '2026-11-06', '2026-11-06', 'ذكرى المسيرة الخضراء', 'Marche Verte'),
  CalendarEntry('independence', 'holiday', '2026-11-18', '2026-11-18', 'عيد الاستقلال', "Fête de l'Indépendance"),
  CalendarEntry('break-2', 'break', '2026-12-06', '2026-12-13', 'الفترة البينية الثانية', '2ème période de vacances'),
  CalendarEntry('new-year', 'holiday', '2027-01-01', '2027-01-01', 'رأس السنة الميلادية', 'Nouvel An'),
  CalendarEntry('independence-manifesto', 'holiday', '2027-01-11', '2027-01-11', 'ذكرى تقديم وثيقة الاستقلال',
      "Manifeste de l'Indépendance"),
  CalendarEntry('amazigh-new-year', 'holiday', '2027-01-14', '2027-01-14', 'رأس السنة الأمازيغية', 'Nouvel An amazigh'),
  CalendarEntry('mid-year', 'break', '2027-01-24', '2027-01-31', 'عطلة منتصف السنة الدراسية', 'Vacances de mi-année'),
  CalendarEntry('break-3', 'break', '2027-03-21', '2027-03-28', 'الفترة البينية الثالثة', '3ème période de vacances'),
  CalendarEntry('labour-day', 'holiday', '2027-05-01', '2027-05-01', 'عيد الشغل', 'Fête du Travail'),
  CalendarEntry('break-4', 'break', '2027-05-09', '2027-05-16', 'الفترة البينية الرابعة', '4ème période de vacances'),
];

class BreakResult {
  final bool current;
  final CalendarEntry entry;
  const BreakResult(this.current, this.entry);
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The entry containing [date] (current) or the first one after it; null when the year is over.
BreakResult? nextBreak([Object? date]) {
  final d = date == null
      ? _iso(DateTime.now())
      : date is DateTime
          ? _iso(date)
          : date.toString();
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(d)) throw MoyenneError('date must be YYYY-MM-DD');
  for (final e in calendar) {
    if (d.compareTo(e.start) >= 0 && d.compareTo(e.end) <= 0) return BreakResult(true, e);
    if (e.start.compareTo(d) > 0) return BreakResult(false, e);
  }
  return null;
}
