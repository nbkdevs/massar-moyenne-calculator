# waliyemassar/massar-moyenne: Moroccan grade (moyenne) calculator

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
composer require waliyemassar/massar-moyenne
```

## Usage

```php
use WaliyeMassar\MassarMoyenne\Calculator;

Calculator::weightedAverage([[14, 7], [12.5, 5], [9, 3], [16, 2]]); // 12.91
Calculator::bacAverage(11, 13.5, 15);                               // 12.63
Calculator::requiredNational(10, 8.5, 12);   // ['value' => 9.75, 'status' => 'reachable']
Calculator::checkMassarCode(' g123456789')['normalized']; // 'G123456789'
```

CLI: `vendor/bin/massar-moyenne bac 11 13.5 15`. PHP 8.1+.


## Links

- Guides from [Waliye Massar](https://waliyemassar.com/) for parents and students
- Source and issues: https://github.com/nbkdevs/massar-moyenne-calculator

## License

MIT © Waliye Massar
