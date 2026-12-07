/* Moyenne calculator UI. Offline; nothing typed here leaves the device. */
(function () {
  'use strict';
  var M = window.MassarMoyenne;
  var T = {
    ar: {
      title: 'حاسبة المعدل', sub: 'معدل المواد، معدل البكالوريا والنقطة المطلوبة في الوطني',
      tabAvg: 'المعدل', tabBac: 'الباكالوريا', tabNeed: 'النقطة المطلوبة', tabCode: 'رمز مسار', tabCal: 'العطل',
      subject: 'المادة', grade: 'النقطة /20', coef: 'المعامل', add: '+ مادة', reset: 'مسح',
      avg: 'المعدل', mention: 'الميزة', national: 'الامتحان الوطني', regional: 'الامتحان الجهوي',
      continuous: 'المراقبة المستمرة', target: 'المعدل المستهدف', calc: 'احسب',
      bacNote: 'المعدل = 50% الوطني + 25% الجهوي + 25% المراقبة المستمرة',
      needOk: 'تحتاج على الأقل', needSecured: 'هدفك مضمون بنقط الجهوي والمراقبة المستمرة.',
      needNo: 'غير ممكن: تحتاج', inNational: 'في الامتحان الوطني',
      code: 'رمز مسار', codeHint: 'تحقق من شكل الرمز فقط (حرف + 9 أرقام). لا تكتب كلمة السر.',
      valid: 'الشكل صحيح', invalid: 'الشكل غير صحيح', now: 'الآن', next: 'القادمة', none: 'لا توجد عطل أخرى هذا الموسم.',
      unofficial: 'أداة غير رسمية ولا تتبع وزارة التربية الوطنية. كل الحسابات تتم على جهازك.',
      sample: ['الرياضيات', 'الفيزياء', 'علوم الحياة والأرض', 'الفرنسية'],
      problems: { has_spaces: 'حُذفت المسافات', has_domain: 'حُذف @taalim.ma', lowercase: 'حُوّلت الحروف إلى كبيرة',
        first_not_letter: 'يجب أن يبدأ بحرف', wrong_length: 'يجب أن يتكون من 10 رموز', non_digit: 'بعد الحرف أرقام فقط', empty: 'فارغ' }
    },
    fr: {
      title: 'Calculateur de moyenne', sub: 'Moyenne des matières, moyenne du bac et note nécessaire au national',
      tabAvg: 'Moyenne', tabBac: 'Bac', tabNeed: 'Note requise', tabCode: 'Code Massar', tabCal: 'Vacances',
      subject: 'Matière', grade: 'Note /20', coef: 'Coef.', add: '+ matière', reset: 'Effacer',
      avg: 'Moyenne', mention: 'Mention', national: 'Examen national', regional: 'Examen régional',
      continuous: 'Contrôle continu', target: 'Moyenne visée', calc: 'Calculer',
      bacNote: 'Moyenne = 50 % national + 25 % régional + 25 % contrôle continu',
      needOk: 'Il vous faut au moins', needSecured: 'Objectif déjà assuré par le régional et le contrôle continu.',
      needNo: 'Impossible : il faudrait', inNational: "à l'examen national",
      code: 'Code Massar', codeHint: 'Vérifie seulement le format (1 lettre + 9 chiffres). Ne tapez jamais de mot de passe.',
      valid: 'Format correct', invalid: 'Format incorrect', now: 'En cours', next: 'Prochaines', none: "Plus de vacances cette année scolaire.",
      unofficial: "Outil non officiel, sans lien avec le ministère de l'Éducation nationale. Tout est calculé sur votre appareil.",
      sample: ['Mathématiques', 'Physique-chimie', 'SVT', 'Français'],
      problems: { has_spaces: 'espaces retirés', has_domain: '@taalim.ma retiré', lowercase: 'mis en majuscules',
        first_not_letter: 'doit commencer par une lettre', wrong_length: 'doit faire 10 caractères', non_digit: 'chiffres seulement après la lettre', empty: 'vide' }
    },
    en: {
      title: 'Grade average calculator', sub: 'Subject averages, bac average and the national-exam mark you need',
      tabAvg: 'Average', tabBac: 'Bac', tabNeed: 'Needed', tabCode: 'Code check', tabCal: 'Breaks',
      subject: 'Subject', grade: 'Grade /20', coef: 'Coef.', add: '+ subject', reset: 'Clear',
      avg: 'Average', mention: 'Mention', national: 'National exam', regional: 'Regional exam',
      continuous: 'Continuous assessment', target: 'Target average', calc: 'Calculate',
      bacNote: 'Average = 50% national + 25% regional + 25% continuous assessment',
      needOk: 'You need at least', needSecured: 'Target already secured by the regional and continuous marks.',
      needNo: 'Not reachable: you would need', inNational: 'on the national exam',
      code: 'Student code', codeHint: 'Checks the format only (1 letter + 9 digits). Never type a password.',
      valid: 'Format OK', invalid: 'Format not valid', now: 'Now', next: 'Next', none: 'No more breaks this school year.',
      unofficial: 'Unofficial tool, not affiliated with the Ministry of National Education. Everything runs on your device.',
      sample: ['Maths', 'Physics', 'Life and earth sciences', 'French'],
      problems: { has_spaces: 'spaces removed', has_domain: '@taalim.ma removed', lowercase: 'upper-cased',
        first_not_letter: 'must start with a letter', wrong_length: 'must be 10 characters', non_digit: 'digits only after the letter', empty: 'empty' }
    }
  };
  var store = (function () { try { return window.localStorage; } catch (e) { return null; } })();
  var lang = (store && store.getItem('mm.lang')) || 'ar';
  var $ = function (id) { return document.getElementById(id); };
  var t = function (k) { return T[lang][k]; };
  var fmt = function (n) { return n.toFixed(2); };

  function el(tag, attrs, text) {
    var e = document.createElement(tag);
    for (var k in attrs) e.setAttribute(k, attrs[k]);
    if (text !== undefined) e.textContent = text;
    return e;
  }
  function mentionText(avg) { var m = M.mention(avg); return lang === 'ar' ? m.ar : (lang === 'fr' ? m.fr : m.en); }

  function addRow(name, grade, coef) {
    var tr = el('tr');
    var a = el('input', { type: 'text', 'class': 'name', 'aria-label': t('subject') }); a.value = name || '';
    var b = el('input', { type: 'text', inputmode: 'decimal', 'class': 'g', 'aria-label': t('grade') }); b.value = grade === undefined ? '' : grade;
    var c = el('input', { type: 'text', inputmode: 'decimal', 'class': 'c', 'aria-label': t('coef') }); c.value = coef === undefined ? '1' : coef;
    var x = el('button', { type: 'button', 'class': 'del', 'aria-label': 'remove' }, '×');
    x.addEventListener('click', function () { tr.remove(); calcAvg(); });
    [a, b, c].forEach(function (i) { i.addEventListener('input', calcAvg); });
    [a, b, c, x].forEach(function (i) { var td = el('td'); td.appendChild(i); tr.appendChild(td); });
    $('rows').appendChild(tr);
  }
  function calcAvg() {
    var items = [], rows = $('rows').querySelectorAll('tr'), bad = false, saved = [];
    rows.forEach(function (r) {
      var g = r.querySelector('.g').value.trim(), c = r.querySelector('.c').value.trim();
      saved.push([r.querySelector('.name').value, g, c]);
      if (g === '') return;
      try { M.weightedAverage([[g, c || 1]]); items.push([g, c || 1]); r.classList.remove('err'); }
      catch (e) { bad = true; r.classList.add('err'); }
    });
    if (store && !/[?&]demo=1/.test(location.search)) store.setItem('mm.rows', JSON.stringify(saved));
    if (!items.length) { $('avgOut').textContent = '–'; $('avgMention').textContent = ''; return; }
    var a = M.weightedAverage(items);
    $('avgOut').textContent = fmt(a) + ' / 20';
    $('avgMention').textContent = t('mention') + ': ' + mentionText(a);
  }
  function num(id) { return $(id).value.trim(); }
  function calcBac() {
    try {
      var a = M.bacAverage(num('bN'), num('bR'), num('bC'));
      $('bacOut').textContent = fmt(a) + ' / 20';
      $('bacMention').textContent = t('mention') + ': ' + mentionText(a);
    } catch (e) { $('bacOut').textContent = '–'; $('bacMention').textContent = ''; }
  }
  function calcNeed() {
    try {
      var r = M.requiredNational(num('nT') || 10, num('nR'), num('nC'));
      var o = $('needOut'); o.textContent = '';
      if (r.status === 'secured') o.textContent = t('needSecured');
      else {
        o.appendChild(document.createTextNode(t(r.status === 'impossible' ? 'needNo' : 'needOk') + ' '));
        o.appendChild(el('bdi', { dir: 'ltr' }, fmt(r.value) + ' / 20'));
        o.appendChild(document.createTextNode(' ' + t('inNational')));
      }
      $('needOut').className = 'out ' + r.status;
    } catch (e) { $('needOut').textContent = '–'; $('needOut').className = 'out'; }
  }
  function calcCode() {
    var v = $('code').value;
    if (!v.trim()) { $('codeOut').textContent = ''; $('codeNotes').textContent = ''; return; }
    var r = M.checkMassarCode(v);
    $('codeOut').textContent = (r.valid ? '✓ ' + t('valid') : '✗ ' + t('invalid')) + ': ' + r.normalized;
    $('codeOut').className = 'out ' + (r.valid ? 'reachable' : 'impossible');
    $('codeNotes').textContent = r.problems.map(function (p) { return T[lang].problems[p]; }).join(' · ');
  }
  function renderCal() {
    var list = $('calList'); list.innerHTML = '';
    var nb = M.nextBreak(new Date());
    var cn = $('calNext'); cn.textContent = '';
    if (!nb) cn.textContent = t('none');
    else {
      cn.appendChild(document.createTextNode((nb.status === 'current' ? t('now') : t('next')) + ': ' + (lang === 'ar' ? nb.ar : nb.fr) + ' '));
      cn.appendChild(el('bdi', { dir: 'ltr', 'class': 'd' }, nb.start + (nb.end !== nb.start ? ' → ' + nb.end : '')));
    }
    M.CALENDAR.forEach(function (e) {
      var li = el('li', { 'class': e.type + (nb && nb.key === e.key ? ' hl' : '') });
      li.appendChild(el('span', { 'class': 'd' }, e.start === e.end ? e.start : e.start + ' → ' + e.end));
      li.appendChild(el('span', {}, lang === 'ar' ? e.ar : e.fr));
      list.appendChild(li);
    });
  }
  function applyLang() {
    document.documentElement.lang = lang;
    document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
    document.querySelectorAll('[data-t]').forEach(function (n) { n.textContent = t(n.getAttribute('data-t')); });
    document.querySelectorAll('.lang button').forEach(function (b) { b.classList.toggle('on', b.getAttribute('data-l') === lang); });
    calcAvg(); calcBac(); calcNeed(); calcCode(); renderCal();
  }
  function showTab(id) {
    document.querySelectorAll('.tabs button').forEach(function (b) { b.classList.toggle('on', b.getAttribute('data-p') === id); });
    document.querySelectorAll('.panel').forEach(function (p) { p.hidden = p.id !== id; });
    if (store) store.setItem('mm.tab', id);
  }

  document.addEventListener('DOMContentLoaded', function () {
    var saved = null;
    try { saved = JSON.parse((store && store.getItem('mm.rows')) || 'null'); } catch (e) { saved = null; }
    var demo = /[?&]demo=1/.test(location.search);
    if (demo) saved = T[lang].sample.map(function (n, i) { return [n, ['14', '12,5', '9', '16'][i], [7, 5, 3, 2][i]]; });
    if (saved && saved.length) saved.forEach(function (r) { addRow(r[0], r[1], r[2]); });
    else T[lang].sample.forEach(function (n, i) { addRow(n, '', [7, 5, 5, 4][i]); });
    $('add').addEventListener('click', function () { addRow('', '', 1); });
    $('reset').addEventListener('click', function () { $('rows').innerHTML = ''; addRow('', '', 1); calcAvg(); });
    ['bN', 'bR', 'bC'].forEach(function (i) { $(i).addEventListener('input', calcBac); });
    ['nT', 'nR', 'nC'].forEach(function (i) { $(i).addEventListener('input', calcNeed); });
    $('code').addEventListener('input', calcCode);
    document.querySelectorAll('.tabs button').forEach(function (b) { b.addEventListener('click', function () { showTab(b.getAttribute('data-p')); }); });
    document.querySelectorAll('.lang button').forEach(function (b) {
      b.addEventListener('click', function () { lang = b.getAttribute('data-l'); if (store) store.setItem('mm.lang', lang); applyLang(); });
    });
    var q = /[?&]tab=(\w+)/.exec(location.search);
    if (demo) { $('bN').value = '11'; $('bR').value = '13.5'; $('bC').value = '15'; $('nR').value = '8.5'; $('nC').value = '12'; $('code').value = ' g123456789'; }
    showTab((q && q[1]) || (store && store.getItem('mm.tab')) || 'pAvg');
    applyLang();
  });
})();
