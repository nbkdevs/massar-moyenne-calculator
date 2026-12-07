/*! massar-moyenne | MIT | Unofficial Moroccan grade (moyenne) calculator. Offline, no network. */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.MassarMoyenne = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  var MAX = 2000; // 20.00 in hundredths

  function toHundredths(x, what) {
    if (typeof x === 'string' && x.trim() !== '') x = Number(x.replace(',', '.'));
    if (typeof x !== 'number' || !isFinite(x)) throw new RangeError(what + ' must be a finite number');
    return Math.floor(x * 100 + 0.5 + 1e-9);
  }
  function grade(x) {
    var g = toHundredths(x, 'grade');
    if (g < 0 || g > MAX) throw new RangeError('grade must be between 0 and 20');
    return g;
  }
  function coef(x) {
    var c = toHundredths(x, 'coefficient');
    if (c <= 0) throw new RangeError('coefficient must be greater than 0');
    return c;
  }
  function divHalfUp(n, d) { return Math.floor((2 * n + d) / (2 * d)); }
  function divCeil(n, d) { return n <= 0 ? -Math.floor(-n / d) : Math.floor((n + d - 1) / d); }
  function out(h) { return h / 100; }

  function subjectAverage(marks) {
    if (!Array.isArray(marks) || marks.length === 0) throw new RangeError('at least one mark is required');
    var s = 0;
    for (var i = 0; i < marks.length; i++) s += grade(marks[i]);
    return out(divHalfUp(s, marks.length));
  }

  // items: [{grade, coef}] or [[grade, coef]]
  function weightedAverage(items) {
    if (!Array.isArray(items) || items.length === 0) throw new RangeError('at least one subject is required');
    var num = 0, den = 0;
    for (var i = 0; i < items.length; i++) {
      var it = items[i];
      var g = grade(Array.isArray(it) ? it[0] : it.grade);
      var c = coef(Array.isArray(it) ? it[1] : (it.coef !== undefined ? it.coef : it.coefficient));
      num += g * c; den += c;
    }
    return out(divHalfUp(num, den));
  }

  function yearAverage(s1, s2) { return out(divHalfUp(grade(s1) + grade(s2), 2)); }

  function bacAverage(national, regional, continuous) {
    return out(divHalfUp(2 * grade(national) + grade(regional) + grade(continuous), 4));
  }

  function requiredNational(target, regional, continuous) {
    if (target === undefined || target === null) target = 10;
    var n = divCeil(4 * grade(target) - grade(regional) - grade(continuous), 2);
    if (n <= 0) return { value: 0, status: 'secured' };
    if (n > MAX) return { value: out(n), status: 'impossible' };
    return { value: out(n), status: 'reachable' };
  }

  var MENTIONS = [
    { key: 'ajourne', min: 0, fr: 'Non admis', ar: 'غير ناجح', en: 'Not passed' },
    { key: 'passable', min: 10, fr: 'Passable', ar: 'مقبول', en: 'Pass' },
    { key: 'assez_bien', min: 12, fr: 'Assez bien', ar: 'مستحسن', en: 'Fairly good' },
    { key: 'bien', min: 14, fr: 'Bien', ar: 'حسن', en: 'Good' },
    { key: 'tres_bien', min: 16, fr: 'Très bien', ar: 'حسن جدا', en: 'Very good' }
  ];
  function mention(avg) {
    var g = grade(avg), m = MENTIONS[0];
    for (var i = 0; i < MENTIONS.length; i++) if (g >= MENTIONS[i].min * 100) m = MENTIONS[i];
    return { key: m.key, fr: m.fr, ar: m.ar, en: m.en };
  }

  function normalizeMassarCode(text) {
    return String(text == null ? '' : text).replace(/\s+/g, '').replace(/@taalim\.ma$/i, '').toUpperCase();
  }
  function checkMassarCode(text) {
    var raw = String(text == null ? '' : text);
    var problems = [];
    var normalized = normalizeMassarCode(raw);
    if (normalized === '') return { normalized: '', valid: false, problems: ['empty'] };
    if (/\s/.test(raw)) problems.push('has_spaces');
    if (/@taalim\.ma\s*$/i.test(raw.trim())) problems.push('has_domain');
    var bare = raw.replace(/\s+/g, '').replace(/@taalim\.ma$/i, '');
    if (bare !== bare.toUpperCase()) problems.push('lowercase');
    if (!/^[A-Z]/.test(normalized)) problems.push('first_not_letter');
    if (normalized.length !== 10) problems.push('wrong_length');
    if (/[^0-9]/.test(normalized.slice(1))) problems.push('non_digit');
    return { normalized: normalized, valid: /^[A-Z][0-9]{9}$/.test(normalized), problems: problems };
  }

  var CALENDAR = [
    ['break-1', 'break', '2026-10-18', '2026-10-25', 'الفترة البينية الأولى', '1ère période de vacances'],
    ['unity-day', 'holiday', '2026-10-31', '2026-10-31', 'عيد الوحدة', "Fête de l'Unité"],
    ['green-march', 'holiday', '2026-11-06', '2026-11-06', 'ذكرى المسيرة الخضراء', 'Marche Verte'],
    ['independence', 'holiday', '2026-11-18', '2026-11-18', 'عيد الاستقلال', "Fête de l'Indépendance"],
    ['break-2', 'break', '2026-12-06', '2026-12-13', 'الفترة البينية الثانية', '2ème période de vacances'],
    ['new-year', 'holiday', '2027-01-01', '2027-01-01', 'رأس السنة الميلادية', 'Nouvel An'],
    ['independence-manifesto', 'holiday', '2027-01-11', '2027-01-11', 'ذكرى تقديم وثيقة الاستقلال', "Manifeste de l'Indépendance"],
    ['amazigh-new-year', 'holiday', '2027-01-14', '2027-01-14', 'رأس السنة الأمازيغية', 'Nouvel An amazigh'],
    ['mid-year', 'break', '2027-01-24', '2027-01-31', 'عطلة منتصف السنة الدراسية', 'Vacances de mi-année'],
    ['break-3', 'break', '2027-03-21', '2027-03-28', 'الفترة البينية الثالثة', '3ème période de vacances'],
    ['labour-day', 'holiday', '2027-05-01', '2027-05-01', 'عيد الشغل', 'Fête du Travail'],
    ['break-4', 'break', '2027-05-09', '2027-05-16', 'الفترة البينية الرابعة', '4ème période de vacances']
  ].map(function (r) { return { key: r[0], type: r[1], start: r[2], end: r[3], ar: r[4], fr: r[5] }; });

  function isoDate(d) {
    if (d === undefined) d = new Date();
    if (d instanceof Date) {
      var p = function (n) { return (n < 10 ? '0' : '') + n; };
      return d.getFullYear() + '-' + p(d.getMonth() + 1) + '-' + p(d.getDate());
    }
    if (typeof d === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(d)) return d;
    throw new RangeError('date must be a Date or YYYY-MM-DD');
  }
  function nextBreak(date) {
    var d = isoDate(date);
    for (var i = 0; i < CALENDAR.length; i++) {
      var e = CALENDAR[i];
      if (d >= e.start && d <= e.end) return Object.assign({ status: 'current' }, e);
      if (e.start > d) return Object.assign({ status: 'upcoming' }, e);
    }
    return null;
  }

  return {
    subjectAverage: subjectAverage,
    weightedAverage: weightedAverage,
    yearAverage: yearAverage,
    bacAverage: bacAverage,
    requiredNational: requiredNational,
    mention: mention,
    normalizeMassarCode: normalizeMassarCode,
    checkMassarCode: checkMassarCode,
    nextBreak: nextBreak,
    CALENDAR: CALENDAR,
    MENTIONS: MENTIONS.map(function (m) { return { key: m.key, min: m.min, fr: m.fr, ar: m.ar, en: m.en }; })
  };
});
