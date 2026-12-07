# massar-moyenne-mcp: MCP server for the Moroccan grade calculator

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

```json
{ "mcpServers": { "massar-moyenne": { "command": "npx", "args": ["-y", "massar-moyenne-mcp"] } } }
```

## Usage

Tools: `weighted_average`, `bac_average`, `required_national`, `check_student_code`, `school_calendar`.
Stdio transport, no configuration, no network. `smithery.yaml` is included for Smithery.


## Links

- Website: https://waliyemassar.com/
- Source and issues: https://github.com/nbkdevs/massar-moyenne-calculator

## License

MIT © Waliye Massar
