# Massar Moyenne Calculator: shared spec

Every package (npm, PyPI, crates.io, pub.dev, NuGet, RubyGems, Packagist, Docker, HF Space, browser
extension, VS Code extension, Android app) implements the same maths, so results match to the
hundredth. Unofficial helper: not affiliated with the Ministry of National Education, never asks for
a password, never connects to any Massar or Moutamadris server. Everything runs offline.

## Grades

Moroccan school marks are out of 20. Every input grade must be a finite number in 0..20.
Internally a grade is stored in hundredths: `g = floor(grade * 100 + 0.5 + 1e-9)` (so 13.255 -> 1326;
the 1e-9 guards binary floating point). Coefficients use the same rule.

`div_half_up(n, d) = floor((2n + d) / (2d))` for n >= 0, d > 0 (integers).
`div_ceil(n, d) = floor((n + d - 1) / d)` for d > 0; for n <= 0 the result is `-floor(-n / d)`.

Results are hundredths turned back into a number with two decimals.

## Functions

1. **subject_average(marks)**: mean of the tests (فروض / contrôles) of one subject.
   `div_half_up(sum g_i, n)`. Error on an empty list.
2. **weighted_average(items)**: items are `(grade, coefficient)`; coefficient finite, > 0, at most
   two decimals (`c` in hundredths, same rule). `div_half_up(sum g_i*c_i, sum c_i)`.
   This is the moyenne générale of a semester (أسدوس) or of the regional/national exam.
3. **year_average(s1, s2)**: annual average = `div_half_up(g1 + g2, 2)` (the two semesters weigh the same).
4. **bac_average(national, regional, continuous)**: Moroccan baccalaureate final average =
   50% national exam + 25% regional exam (1ère bac) + 25% continuous assessment (2ème bac).
   `div_half_up(2N + R + C, 4)`.
5. **required_national(target, regional, continuous)**: smallest national-exam average that reaches
   `target` (default 10). `div_ceil(4T - R - C, 2)` hundredths. Status:
   `secured` if the value is <= 0 (returned value is 0), `impossible` if > 2000, else `reachable`.
6. **mention(average)**: `ajourne` < 10, `passable` 10..<12, `assez_bien` 12..<14, `bien` 14..<16,
   `tres_bien` >= 16. Labels:

| key | fr | ar | en |
|---|---|---|---|
| ajourne | Non admis | غير ناجح | Not passed |
| passable | Passable | مقبول | Pass |
| assez_bien | Assez bien | مستحسن | Fairly good |
| bien | Bien | حسن | Good |
| tres_bien | Très bien | حسن جدا | Very good |

7. **normalize_massar_code(text)**: trim, drop every whitespace, drop a trailing `@taalim.ma`
   (any case), upper-case. **check_massar_code(text)** returns `{ normalized, valid, problems[] }`,
   valid when the normalized value is one Latin letter followed by 9 digits (example `G123456789`).
   Problems (keys): `empty`, `has_spaces`, `has_domain`, `lowercase`, `first_not_letter`,
   `wrong_length`, `non_digit`. A format check only: it cannot tell whether a code exists.
8. **calendar 2026-2027** (ministerial decision 047.26, as summarised on waliyemassar.com): school
   breaks and national holidays below. `next_break(date)` returns the break that contains `date`
   (`status: current`) or else the first one that starts after it (`status: upcoming`), or none.

| key | type | start | end | ar | fr |
|---|---|---|---|---|---|
| break-1 | break | 2026-10-18 | 2026-10-25 | الفترة البينية الأولى | 1ère période de vacances |
| unity-day | holiday | 2026-10-31 | 2026-10-31 | عيد الوحدة | Fête de l'Unité |
| green-march | holiday | 2026-11-06 | 2026-11-06 | ذكرى المسيرة الخضراء | Marche Verte |
| independence | holiday | 2026-11-18 | 2026-11-18 | عيد الاستقلال | Fête de l'Indépendance |
| break-2 | break | 2026-12-06 | 2026-12-13 | الفترة البينية الثانية | 2ème période de vacances |
| new-year | holiday | 2027-01-01 | 2027-01-01 | رأس السنة الميلادية | Nouvel An |
| independence-manifesto | holiday | 2027-01-11 | 2027-01-11 | ذكرى تقديم وثيقة الاستقلال | Manifeste de l'Indépendance |
| amazigh-new-year | holiday | 2027-01-14 | 2027-01-14 | رأس السنة الأمازيغية | Nouvel An amazigh |
| mid-year | break | 2027-01-24 | 2027-01-31 | عطلة منتصف السنة الدراسية | Vacances de mi-année |
| break-3 | break | 2027-03-21 | 2027-03-28 | الفترة البينية الثالثة | 3ème période de vacances |
| labour-day | holiday | 2027-05-01 | 2027-05-01 | عيد الشغل | Fête du Travail |
| break-4 | break | 2027-05-09 | 2027-05-16 | الفترة البينية الرابعة | 4ème période de vacances |

Religious holidays (Eid al-Fitr about 9-11 Mar 2027, Eid al-Adha about 15-17 May 2027, 1 Muharram
about 6 Jun 2027) depend on the moon sighting and are not in the table.

## Reference values (every test suite pins these)

- subject_average([12, 15.5, 9]) = 12.17
- weighted_average([(14,7),(12.5,5),(9,3),(16,2)]) = 12.91
- year_average(11.25, 13.5) = 12.38
- bac_average(11, 13.5, 15) = 12.63
- required_national(10, 8.5, 12) = 9.75 reachable; required_national(12, 16, 17) = 7.5;
  required_national(10, 19, 20) = 0.5;
  required_national(8, 20, 20) -> 0 secured; required_national(18, 10, 10) = 26 impossible
- mention(9.99) = ajourne, mention(12) = assez_bien, mention(16) = tres_bien
- check_massar_code(" g123456789@taalim.ma ") -> normalized G123456789, valid, problems
  [has_spaces, has_domain, lowercase]; check_massar_code("G12345") -> wrong_length
- next_break(2026-12-07) = break-2 current; next_break(2026-12-14) = new-year upcoming;
  next_break(2027-06-01) = none
