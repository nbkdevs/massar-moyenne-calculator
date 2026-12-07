# WaliyeMassar.MassarMoyenne: Moroccan grade (moyenne) calculator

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
dotnet add package WaliyeMassar.MassarMoyenne
```

## Usage

```csharp
using WaliyeMassar.MassarMoyenne;

Calculator.WeightedAverage(new[] { (14m, 7m), (12.5m, 5m), (9m, 3m), (16m, 2m) }); // 12.91
Calculator.BacAverage(11m, 13.5m, 15m);                                           // 12.63
Calculator.RequiredNational(10m, 8.5m, 12m);   // Required { Value = 9.75, Status = Reachable }
Calculator.MentionFor(12.91m).Fr;              // "Assez bien"
Calculator.CheckMassarCode(" g123456789 ").Valid; // true
```

Results are `decimal`. Targets .NET 8.


## Links

- Step-by-step sign-in help: [massar login](https://waliyemassar.com/massar-service-login/)
- Source and issues: https://github.com/nbkdevs/massar-moyenne-calculator

## License

MIT © Waliye Massar
