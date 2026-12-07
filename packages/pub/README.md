# massar_moyenne: Moroccan grade (moyenne) calculator

> Unofficial helper. Not affiliated with the Ministry of National Education. It never asks for a
> password and never connects to Massar or Moutamadris; to see real marks, use the official portals
> ending in `men.gov.ma`.

Unofficial Moroccan grade calculator for students and parents:

- **Weighted average (moyenne)** out of 20 from grades and coefficients, plus the mention
  (Passable, Assez bien, Bien, Très bien / مقبول، مستحسن، حسن، حسن جدا).
- **Subject average** of several tests and the **annual average** of two semesters.
- **Bac average**: 50% national exam + 25% regional exam + 25% continuous assessment.
- **Mark needed on the national exam** to reach a target (10 by default), or whether it is already secured or out of reach.
- **Code Massar format check**: one letter + 9 digits; strips spaces and a pasted `@taalim.ma`. Format only.
- **2026-2027 school calendar**: the five school breaks and national holidays, and the current or next break for any date.

All maths runs in hundredths with round-half-up, so every port gives the same result
(see [SPEC.md](https://github.com/nbkdevs/massar-moyenne-calculator/blob/main/packages/SPEC.md)). No dependencies, no network.

## Install

```sh
dart pub add massar_moyenne
dart pub global activate massar_moyenne   # CLI
```

## Usage

```dart
import 'package:massar_moyenne/massar_moyenne.dart';

weightedAverage(const [Subject(14, 7), Subject(12.5, 5), Subject(9, 3), Subject(16, 2)]); // 12.91
bacAverage(11, 13.5, 15);                    // 12.63
requiredNational(10, 8.5, 12).value;         // 9.75
checkMassarCode(' g123456789').normalized;   // 'G123456789'
nextBreak('2026-12-07')!.entry.key;          // 'break-2'
```

The Android app "Moyenne & Bac Calculator" in this repo is built on this package.


## Links

- Guides to the [massar](https://waliyemassar.com/) platform for students and parents
- Source and issues: https://github.com/nbkdevs/massar-moyenne-calculator

## License

MIT © Waliye Massar
