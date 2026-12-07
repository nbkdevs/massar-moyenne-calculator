# Massar Moyenne Calculator · حاسبة المعدل

> Unofficial helper. Not affiliated with the Ministry of National Education. It never asks for a
> password and never connects to Massar or Moutamadris; real marks are only on the official portals
> ending in `men.gov.ma`.

A free Moroccan grade calculator for students and parents: weighted **moyenne** out of 20 with
coefficients, the **bac average** (50% national + 25% regional + 25% continuous assessment), the
**mark still needed on the national exam**, mentions in French and Arabic, an offline **Code Massar
format check** and the **2026-2027 school breaks**. The same maths ships as an Android app, browser
extensions, a VS Code extension, a Docker API, an MCP server, an agent skill and libraries for seven
languages.

Built for families who follow school results with the [Massar Service](https://waliyemassar.com/) guides
(login help, results, absences and the school calendar).

```text
$ npx massar-moyenne weighted 14:7 12.5:5 9:3 16:2
Weighted average: 12.91/20
Mention: Assez bien | مستحسن | Fairly good

$ npx massar-moyenne need 8.5 12 --target 12
To reach 12/20 you need at least 13.75/20 on the national exam.
```

## What is in this repo

| Path | What |
|---|---|
| `app/` | Flutter (Material 3) Android app "Moyenne & Bac Calculator" (Arabic / French). No permissions beyond Flutter's defaults. |
| `packages/npm` | `massar-moyenne` (JavaScript library + CLI, TypeScript types, also works in the browser) |
| `packages/pypi` | `massar-moyenne` (Python library + CLI) |
| `packages/crates` | `massar-moyenne` (Rust library + CLI) |
| `packages/pub` | `massar_moyenne` (Dart library + CLI; the app uses it) |
| `packages/nuget` | `WaliyeMassar.MassarMoyenne` (.NET 8 library, decimal results) |
| `packages/rubygems` | `massar-moyenne` (Ruby gem + CLI) |
| `composer.json` + `packages/packagist` | `waliyemassar/massar-moyenne` (PHP 8.1+) |
| `packages/docker` | `iamnazzal/massar-moyenne` (JSON API + calculator page) |
| `packages/hf-space` | Hugging Face static Space "Moyenne & Bac Calculator (Morocco)" |
| `packages/mcp` | `massar-moyenne-mcp` MCP server (stdio) + `smithery.yaml` |
| `packages/vscode` | VS Code / Open VSX extension: calculator panel + Markdown table commands |
| `skills/massar-moyenne` | Agent skill (ClawHub / SKILL.md), instruction-only |
| `extensions/` | "Moyenne & Bac Calculator (Maroc)" for Chrome, Edge and Firefox: zero permissions, offline |
| `themes/` | "Zellige Morning" Chrome theme and Firefox theme |
| `web/` | The one calculator page every web copy is built from (`tools/build_web.py`) |
| `listings/` | Store listings, the single-file HTML calculator and submission notes |
| `packages/SPEC.md` | Formulas, rounding and the reference values every test suite pins |

## Formulas

- Weighted average = Σ(grade × coefficient) ÷ Σ coefficients, rounded half up to 0.01.
- Bac average = 0.50 × national + 0.25 × regional + 0.25 × continuous assessment.
- National mark needed for target T = (4T − regional − continuous) ÷ 2, rounded up.
- Mentions: < 10 non admis, 10 passable, 12 assez bien, 14 bien, 16 très bien.
- Code Massar format: one letter + 9 digits (e.g. `G123456789`). Format only; it cannot tell whether a code exists.
- School breaks 2026-2027 (decision 047.26): 18–25 Oct, 6–13 Dec 2026, 24–31 Jan, 21–28 Mar, 9–16 May 2027.

## Build and test

```sh
python3 tools/build_web.py        # web copies + extension zips
python3 themes/make_theme.py      # Chrome + Firefox theme zips
(cd packages/npm && npm test)     # and pytest, cargo test, dart test, dotnet test, ruby, phpunit
```

## Links

- Privacy: [PRIVACY.md](PRIVACY.md)
- Source: https://github.com/nbkdevs/massar-moyenne-calculator

## License

MIT © Waliye Massar
