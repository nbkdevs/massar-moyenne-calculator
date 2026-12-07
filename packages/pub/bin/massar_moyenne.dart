import 'dart:io';

import 'package:massar_moyenne/massar_moyenne.dart';

const help = '''massar_moyenne: unofficial Moroccan grade (moyenne) calculator. Offline.

  massar_moyenne subject 12 15.5 9            mean of one subject's tests
  massar_moyenne weighted 14:7 12.5:5 9:3     weighted average, grade:coefficient
  massar_moyenne year 11.25 13.5              annual average from two semesters
  massar_moyenne bac 11 13.5 15               bac average: national regional continuous
  massar_moyenne need 8.5 12 [--target 12]    national-exam average you still need
  massar_moyenne mention 14.2                 mention for an average
  massar_moyenne code G123456789              check a Code Massar format (never sent anywhere)
  massar_moyenne holidays [YYYY-MM-DD]        current or next school break 2026-2027

Not affiliated with the Ministry of National Education. Never type a password here.''';

String _m(num a) {
  final m = mention(a);
  return '${m.fr} | ${m.ar} | ${m.en}';
}

String run(List<String> argv) {
  if (argv.isEmpty) return help;
  final a = [...argv.skip(1)];
  num target = 10;
  final i = a.indexOf('--target');
  if (i >= 0) {
    target = parseGrade(a[i + 1]);
    a.removeRange(i, i + 2);
  }
  String f(num x) => '${x.toStringAsFixed(2)}/20';
  switch (argv.first) {
    case 'subject':
      return 'Subject average: ${f(subjectAverage(a.map(parseGrade).toList()))}';
    case 'weighted':
      final v = weightedAverage(a.map((s) {
        final p = s.split(':');
        return Subject(parseGrade(p[0]), p.length > 1 ? parseGrade(p[1]) : 1);
      }).toList());
      return 'Weighted average: ${f(v)}\nMention: ${_m(v)}';
    case 'year':
      final v = yearAverage(parseGrade(a[0]), parseGrade(a[1]));
      return 'Annual average: ${f(v)}\nMention: ${_m(v)}';
    case 'bac':
      final v = bacAverage(parseGrade(a[0]), parseGrade(a[1]), parseGrade(a[2]));
      return 'Bac average (50% national + 25% regional + 25% continuous): ${f(v)}\nMention: ${_m(v)}';
    case 'need':
      final r = requiredNational(target, parseGrade(a[0]), parseGrade(a[1]));
      return switch (r.status) {
        Status.secured => 'Target $target/20 is already secured by the regional and continuous marks.',
        Status.impossible => 'Target $target/20 needs ${f(r.value)} on the national exam: not reachable.',
        Status.reachable => 'To reach $target/20 you need at least ${f(r.value)} on the national exam.',
      };
    case 'mention':
      return _m(parseGrade(a[0]));
    case 'code':
      final c = checkMassarCode(a.join(' '));
      var s = '${c.valid ? 'Format OK' : 'Format not valid'}: ${c.normalized.isEmpty ? '(empty)' : c.normalized}';
      if (c.problems.isNotEmpty) s += '\nNotes: ${c.problems.join(', ')}';
      return '$s\nFormat check only; it cannot tell whether a code exists.';
    case 'holidays':
      final b = nextBreak(a.isEmpty ? null : a[0]);
      if (b == null) return 'No more breaks in the 2026-2027 calendar.';
      final e = b.entry;
      return '${b.current ? 'Now' : 'Next'}: ${e.fr} | ${e.ar} (${e.start} to ${e.end})';
  }
  return help;
}

void main(List<String> argv) {
  try {
    stdout.writeln(run(argv));
  } on MoyenneError catch (e) {
    stderr.writeln('Error: $e');
    exitCode = 1;
  } on RangeError {
    stderr.writeln('Error: missing argument');
    exitCode = 1;
  }
}
