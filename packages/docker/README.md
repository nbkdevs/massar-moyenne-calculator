# massar-moyenne: Moroccan grade calculator (Docker)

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
docker run --rm -p 8080:8080 iamnazzal/massar-moyenne
# open http://localhost:8080/  (calculator page, Arabic / French / English)
```

## Usage

| Endpoint | What it does |
|---|---|
| `GET /api/average?grades=14:7,12.5:5,9:3` | Weighted average + mention |
| `GET /api/subject?marks=12,15.5,9` | Mean of one subject's tests |
| `GET /api/year?s1=11.25&s2=13.5` | Annual average |
| `GET /api/bac?national=11&regional=13.5&continuous=15` | Bac average 50/25/25 + mention |
| `GET /api/need?regional=8.5&continuous=12&target=10` | National-exam mark needed |
| `GET /api/mention?average=14.2` | Mention (fr/ar/en) |
| `GET /api/code?value=G123456789` | Code Massar format check |
| `GET /api/calendar`, `/api/next-break?date=2026-12-07` | 2026-2027 school breaks |
| `GET /healthz` | Health check |

Image: `node:22-alpine`, runs as the unprivileged `node` user on port 8080, no outbound requests,
nothing stored. Tags: `1.0.0`, `latest` (linux/amd64, linux/arm64).


## Links

- Parent and student guides: [massar](https://waliyemassar.com/)
- Source and issues: https://github.com/nbkdevs/massar-moyenne-calculator

## License

MIT © Waliye Massar
