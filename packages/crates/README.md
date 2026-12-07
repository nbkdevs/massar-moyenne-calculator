# massar-moyenne: Moroccan grade (moyenne) calculator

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
cargo add massar-moyenne
cargo install massar-moyenne   # CLI
```

## Usage

```rust
use massar_moyenne::*;

assert_eq!(weighted_average(&[(14.0, 7.0), (12.5, 5.0), (9.0, 3.0), (16.0, 2.0)]).unwrap(), 12.91);
assert_eq!(bac_average(11.0, 13.5, 15.0).unwrap(), 12.63);
let r = required_national(Some(10.0), 8.5, 12.0).unwrap();
assert_eq!((r.value, r.status), (9.75, Status::Reachable));
assert!(check_massar_code(" g123456789@taalim.ma ").valid);
```

```text
$ massar-moyenne weighted 14:7 12.5:5 9:3 16:2
Weighted average: 12.91/20
Mention: Assez bien | مستحسن | Fairly good

$ massar-moyenne bac 11 13.5 15
Bac average (50% national + 25% regional + 25% continuous): 12.63/20

$ massar-moyenne need 8.5 12 --target 10
To reach 10/20 you need at least 9.75/20 on the national exam.

$ massar-moyenne code " g123456789@taalim.ma"
Format OK: G123456789

$ massar-moyenne holidays 2026-12-07
Now: 2ème période de vacances | الفترة البينية الثانية (2026-12-06 to 2026-12-13)
```

## Links

- Login, results and calendar guides: [Massar Service](https://waliyemassar.com/)
- Source and issues: https://github.com/nbkdevs/massar-moyenne-calculator

## License

MIT © Waliye Massar
