# Brand and naming

| Field | Value |
|---|---|
| Target site | https://waliyemassar.com/ ("Massar Service", Arabic RTL guide site for Morocco's Massar / Moutamadris platform; independent, says it is not the official site) |
| Brand / author / publisher | Waliye Massar |
| Main keywords (dofollow anchors) | "massar service", "massar" |
| Variations (nofollow anchors) | "مسار", "massar moutamadris", "massar login", "massar waliye", brand "Waliye Massar", naked URL |
| Inner pages used with variations | /waliye-massar/ (massar waliye), /moutamadris/ (massar moutamadris), /massar-service-login/ (massar login) |
| Homepage / support / website fields | https://waliyemassar.com/ |
| Privacy page | https://waliyemassar.com/privacy-policy/ |
| Contact email | nbkdevs@gmail.com |
| License | MIT |
| Version | 1.0.0 everywhere |
| Asset concept | Unofficial Moroccan grade calculator: weighted moyenne, bac 50/25/25, national mark needed, mentions, Code Massar format check, 2026-2027 breaks |
| Safety rules | Never collect passwords, never connect to Ministry services, always say "unofficial / not affiliated". Store-facing names avoid "Massar" where the store could read it as impersonation (browser stores, Amazon). |

## Anchor plan (one site link per page, two at most)

| Page | Link type (playbook) | Anchor | Target |
|---|---|---|---|
| GitHub README (also Codeberg, Bitbucket, GitLab, Packagist page, SourceForge) | dofollow per playbook | Massar Service | / |
| Hugging Face Space (page + README) | dofollow | Massar Service | / |
| Docker Hub README + image page link | dofollow | massar | / |
| crates.io README | dofollow | Massar Service | / |
| docs.rs (lib.rs docs) | dofollow | massar | / |
| pub.dev README | dofollow (treated as such in past projects) | massar | / |
| ClawHub / SKILL.md | dofollow | Massar Service | / |
| HTML file (listings/html) | n/a | Massar Service | / |
| npm README | nofollow | massar waliye | /waliye-massar/ |
| PyPI README | nofollow | مسار | / |
| RubyGems README | nofollow | massar moutamadris | /moutamadris/ |
| NuGet README | nofollow | massar login | /massar-service-login/ |
| Packagist package README | nofollow | Waliye Massar (brand) | / |
| VS Code / Open VSX README | nofollow | naked URL | / |
| MCP README / Smithery | nofollow | naked URL | / |
| Android app About screen | in-app | naked URL | / |
| Browser extension + themes | homepage + support fields only | (no text link, no brand) | / |
| Amazon description | no URL in the description; website field only | – | / |

## Names per platform

| Platform | Name |
|---|---|
| GitHub | `nbkdevs/massar-moyenne-calculator` |
| npm | `massar-moyenne`, `massar-moyenne-mcp` |
| PyPI | `massar-moyenne` (import `massar_moyenne`) |
| crates.io | `massar-moyenne` |
| pub.dev | `massar_moyenne` |
| NuGet | `WaliyeMassar.MassarMoyenne` |
| RubyGems | `massar-moyenne` |
| Packagist | `waliyemassar/massar-moyenne` |
| Docker Hub | `iamnazzal/massar-moyenne` |
| Hugging Face Space | `iamnazzal/massar-moyenne-calculator` |
| ClawHub | `nbkdevs/massar-moyenne` |
| Smithery | `massar-moyenne-mcp` |
| Android app (Amazon Appstore) | "Moyenne & Bac Calculator", `com.nbkdevs.moyennebac` |
| Chrome / Edge / Firefox extension | "Moyenne & Bac Calculator (Maroc)", gecko id `moyenne-bac-calculator@nbkdevs` |
| Chrome / Firefox theme | "Zellige Morning", gecko id `zellige-morning-theme@nbkdevs` |
| VS Code / Open VSX | `nbkdevs.massar-moyenne-calculator` |
| SourceForge | "Massar Moyenne Calculator" |

All registry names returned 404 (free) on 7 Dec 2026.
