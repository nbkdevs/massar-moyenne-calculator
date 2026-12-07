# Browser extension listings: Moyenne & Bac Calculator (Maroc)

Not submitted. Packages (MV3, `"permissions": []`, no host access, no content or background scripts):
`extensions/dist/moyenne-bac-calculator-{chrome,edge,firefox}-1.0.0.zip`.
The extension's code, popup, name and description contain no link to, or mention of, any website or brand
(the build script fails if "massar", "مسار", "waliye", "moutamadris" or "taalim.ma" appear).

| Field | Value |
|---|---|
| Name | Moyenne & Bac Calculator (Maroc) |
| Version | 1.0.0 |
| Category | Chrome: Education (fallback Tools) · Edge: Education · Firefox: Education / Other |
| Homepage / website URL | https://waliyemassar.com/ |
| Support URL | https://waliyemassar.com/ |
| Privacy policy URL | https://waliyemassar.com/privacy-policy/ |
| Icon 128 | store-graphics/extension-icon-128.png |
| Edge logo 300x300 | store-graphics/edge-logo-300x300.png |
| Small promo tile 440x280 | store-graphics/extension-promo-440x280.png |
| Marquee 1400x560 (CWS, optional) | store-graphics/extension-marquee-1400x560.png |
| Screenshots 1280x800 | store-graphics/extension-screenshot-{1-average,2-bac,3-needed,4-code,5-breaks}-1280x800.png (640x400 copies too) |
| Languages | Arabic, French, English (UI switch in the popup) |
| Search terms | moyenne, calcul moyenne, bac maroc, حساب المعدل, grade calculator, moyenne générale, note examen national |
| Data collection | none |
| Firefox gecko id | moyenne-bac-calculator@nbkdevs (strict_min_version 142.0, data_collection_permissions none) |

## Summary (max 132)

Moroccan grade average out of 20, bac average 50/25/25, national-exam mark needed, mentions and school breaks. Offline.

## Description

A quick grade calculator for Moroccan students and parents, in Arabic, French or English.

- Moyenne: type each subject's grade out of 20 and its coefficient to get the weighted average and the mention (Passable, Assez bien, Bien, Très bien).
- Bac: the baccalaureate average from the national exam (50%), the regional exam (25%) and continuous assessment (25%).
- Mark needed: enter the regional and continuous marks and a target (10, 12, 14...) to see the minimum you need on the national exam, or whether the target is already secured.
- Student code check: checks the format of a student code (one letter followed by 9 digits) and fixes spaces and lower case. Format only, nothing is sent.
- School breaks 2026-2027: the current or next break highlighted, with national holidays.

Unofficial tool, not affiliated with the Ministry of National Education. It never asks for a password and never connects to any school platform.

Private by design: no permissions, no account, no tracking, no network requests. Your last grades and language are saved only in the browser on your device.

## Single purpose

Calculate school grade averages (weighted average, bac average, mark needed) from numbers the user types into the popup, with a school-break calendar.

## Permission justification

The extension requests no permissions and no host access. It has no background script, content script or remote code. It uses the page's localStorage inside its own popup to remember the last grades and the language.

## Remote code

No. All JavaScript is in the package.

## Notes for certification / reviewers

- No login, no setup. Click the toolbar icon.
- Moyenne tab: enter 14 (coef 7), 12,5 (5), 9 (3), 16 (2) → 12.91 / 20, mention Assez bien.
- Bac tab: national 11, regional 13.5, continuous 15 → 12.63 / 20.
- Mark needed tab: target 10, regional 8.5, continuous 12 → at least 9.75 / 20.
- Student code tab: " g123456789" → format OK, G123456789.
- Plain HTML, CSS and JavaScript, no build step, no minification, no remote code; manifest `"permissions": []`.
