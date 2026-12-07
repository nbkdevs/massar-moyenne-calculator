#!/usr/bin/env python3
"""Writes every package README from one template. One site link per README, anchors per BRAND.md:
dofollow listings get a main keyword ("Massar Service" / "massar"), nofollow listings get a variation,
the brand or the naked URL. Run: python3 tools/make_readmes.py"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = "https://waliyemassar.com/"
REPO = "https://github.com/nbkdevs/massar-moyenne-calculator"

WHAT = """- **Weighted average (moyenne)** out of 20 from grades and coefficients, plus the mention
  (Passable, Assez bien, Bien, Très bien / مقبول، مستحسن، حسن، حسن جدا).
- **Subject average** of several tests and the **annual average** of two semesters.
- **Bac average**: 50% national exam + 25% regional exam + 25% continuous assessment.
- **Mark needed on the national exam** to reach a target (10 by default), or whether it is already secured or out of reach.
- **Code Massar format check**: one letter + 9 digits; strips spaces and a pasted `@taalim.ma`. Format only.
- **2026-2027 school calendar**: the five school breaks and national holidays, and the current or next break for any date.

All maths runs in hundredths with round-half-up, so every port gives the same result
(see [SPEC.md](REPO/blob/main/packages/SPEC.md)). No dependencies, no network.""".replace("REPO", REPO)

UNOFFICIAL = """> Unofficial helper. Not affiliated with the Ministry of National Education. It never asks for a
> password and never connects to Massar or Moutamadris; to see real marks, use the official portals
> ending in `men.gov.ma`."""


def write(rel, title, install, usage, link_line, extra=""):
    body = f"""# {title}

{UNOFFICIAL}

Unofficial Moroccan grade calculator for students and parents:

{WHAT}

## Install

{install}

## Usage

{usage}
{extra}
## Links

- {link_line}
- Source and issues: {REPO}

## License

MIT © Waliye Massar
"""
    (ROOT / rel).write_text(body)


CLI = """```text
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
```"""

write("packages/npm/README.md", "massar-moyenne: Moroccan grade (moyenne) calculator",
      "```sh\nnpm install massar-moyenne\nnpx massar-moyenne bac 11 13.5 15\n```",
      """```js
const m = require('massar-moyenne');

m.weightedAverage([[14, 7], [12.5, 5], [9, 3], [16, 2]]); // 12.91
m.bacAverage(11, 13.5, 15);                                // 12.63
m.requiredNational(10, 8.5, 12);                           // { value: 9.75, status: 'reachable' }
m.mention(12.91);                                          // { key: 'assez_bien', fr: 'Assez bien', ar: 'مستحسن', en: 'Fairly good' }
m.checkMassarCode(' g123456789@taalim.ma');                // { normalized: 'G123456789', valid: true, problems: [...] }
m.nextBreak('2026-12-07');                                 // { status: 'current', key: 'break-2', ... }
```

The same file works in the browser as `window.MassarMoyenne`. TypeScript types included.

""" + CLI,
      f"Parent guides to the student space: [massar waliye]({SITE}waliye-massar/)")

write("packages/pypi/README.md", "massar-moyenne: Moroccan grade (moyenne) calculator",
      "```sh\npip install massar-moyenne\n```",
      """```python
import massar_moyenne as m

m.weighted_average([(14, 7), (12.5, 5), (9, 3), (16, 2)])  # 12.91
m.bac_average(11, 13.5, 15)                                # 12.63
m.required_national(10, 8.5, 12)                           # {'value': 9.75, 'status': 'reachable'}
m.mention(12.91)["fr"]                                     # 'Assez bien'
m.check_massar_code(" g123456789@taalim.ma")["normalized"] # 'G123456789'
m.next_break("2026-12-07")["key"]                          # 'break-2'
```

""" + CLI,
      f"دليل منصة [مسار]({SITE}): login help, results and the school calendar")

write("packages/rubygems/README.md", "massar-moyenne: Moroccan grade (moyenne) calculator",
      "```sh\ngem install massar-moyenne\n```",
      """```ruby
require "massar_moyenne"

MassarMoyenne.weighted_average([[14, 7], [12.5, 5], [9, 3], [16, 2]]) # => 12.91
MassarMoyenne.bac_average(11, 13.5, 15)                               # => 12.63
MassarMoyenne.required_national(10, 8.5, 12)                          # => { value: 9.75, status: "reachable" }
MassarMoyenne.check_massar_code("g123456789")[:valid]                 # => true
```

""" + CLI,
      f"Student and parent space explained: [massar moutamadris]({SITE}moutamadris/)")

write("packages/nuget/README.md", "WaliyeMassar.MassarMoyenne: Moroccan grade (moyenne) calculator",
      "```sh\ndotnet add package WaliyeMassar.MassarMoyenne\n```",
      """```csharp
using WaliyeMassar.MassarMoyenne;

Calculator.WeightedAverage(new[] { (14m, 7m), (12.5m, 5m), (9m, 3m), (16m, 2m) }); // 12.91
Calculator.BacAverage(11m, 13.5m, 15m);                                           // 12.63
Calculator.RequiredNational(10m, 8.5m, 12m);   // Required { Value = 9.75, Status = Reachable }
Calculator.MentionFor(12.91m).Fr;              // "Assez bien"
Calculator.CheckMassarCode(" g123456789 ").Valid; // true
```

Results are `decimal`. Targets .NET 8.
""",
      f"Step-by-step sign-in help: [massar login]({SITE}massar-service-login/)")

write("packages/packagist/README.md", "waliyemassar/massar-moyenne: Moroccan grade (moyenne) calculator",
      "```sh\ncomposer require waliyemassar/massar-moyenne\n```",
      """```php
use WaliyeMassar\\MassarMoyenne\\Calculator;

Calculator::weightedAverage([[14, 7], [12.5, 5], [9, 3], [16, 2]]); // 12.91
Calculator::bacAverage(11, 13.5, 15);                               // 12.63
Calculator::requiredNational(10, 8.5, 12);   // ['value' => 9.75, 'status' => 'reachable']
Calculator::checkMassarCode(' g123456789')['normalized']; // 'G123456789'
```

CLI: `vendor/bin/massar-moyenne bac 11 13.5 15`. PHP 8.1+.
""",
      f"Guides from [Waliye Massar]({SITE}) for parents and students")

write("packages/crates/README.md", "massar-moyenne: Moroccan grade (moyenne) calculator",
      "```sh\ncargo add massar-moyenne\ncargo install massar-moyenne   # CLI\n```",
      """```rust
use massar_moyenne::*;

assert_eq!(weighted_average(&[(14.0, 7.0), (12.5, 5.0), (9.0, 3.0), (16.0, 2.0)]).unwrap(), 12.91);
assert_eq!(bac_average(11.0, 13.5, 15.0).unwrap(), 12.63);
let r = required_national(Some(10.0), 8.5, 12.0).unwrap();
assert_eq!((r.value, r.status), (9.75, Status::Reachable));
assert!(check_massar_code(" g123456789@taalim.ma ").valid);
```

""" + CLI,
      f"Login, results and calendar guides: [Massar Service]({SITE})")

write("packages/pub/README.md", "massar_moyenne: Moroccan grade (moyenne) calculator",
      "```sh\ndart pub add massar_moyenne\ndart pub global activate massar_moyenne   # CLI\n```",
      """```dart
import 'package:massar_moyenne/massar_moyenne.dart';

weightedAverage(const [Subject(14, 7), Subject(12.5, 5), Subject(9, 3), Subject(16, 2)]); // 12.91
bacAverage(11, 13.5, 15);                    // 12.63
requiredNational(10, 8.5, 12).value;         // 9.75
checkMassarCode(' g123456789').normalized;   // 'G123456789'
nextBreak('2026-12-07')!.entry.key;          // 'break-2'
```

The Android app "Moyenne & Bac Calculator" in this repo is built on this package.
""",
      f"Guides to the [massar]({SITE}) platform for students and parents")

write("packages/docker/README.md", "massar-moyenne: Moroccan grade calculator (Docker)",
      "```sh\ndocker run --rm -p 8080:8080 iamnazzal/massar-moyenne\n# open http://localhost:8080/  (calculator page, Arabic / French / English)\n```",
      """| Endpoint | What it does |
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
""",
      f"Parent and student guides: [massar]({SITE})")

write("packages/mcp/README.md", "massar-moyenne-mcp: MCP server for the Moroccan grade calculator",
      "```json\n{ \"mcpServers\": { \"massar-moyenne\": { \"command\": \"npx\", \"args\": [\"-y\", \"massar-moyenne-mcp\"] } } }\n```",
      """Tools: `weighted_average`, `bac_average`, `required_national`, `check_student_code`, `school_calendar`.
Stdio transport, no configuration, no network. `smithery.yaml` is included for Smithery.
""",
      f"Website: {SITE}")
print("package READMEs written")
