# Source mirrors: GitHub, GitLab, Codeberg, Bitbucket, SourceForge

The root README carries the dofollow anchor "Massar Service" → https://waliyemassar.com/ in its first section, so every mirror landing page carries the site link. Set the repo description and website field on each.

- Description: Unofficial Moroccan grade calculator: moyenne, bac average 50/25/25, national-exam mark needed, Code Massar format check. App, extensions, libraries.
- Website: https://waliyemassar.com/
- Topics: massar, moyenne, morocco, bac, grade-calculator, education, flutter, chrome-extension

| Mirror | How | Needs |
|---|---|---|
| GitHub `nbkdevs/massar-moyenne-calculator` | `gh repo create nbkdevs/massar-moyenne-calculator --public --source . --push --description "…" --homepage https://waliyemassar.com/` | valid GH token (the box's GH_TOKEN returns 401 today) |
| GitLab `nbkdevs/massar-moyenne-calculator` | Import from GitHub (sign in via Google/GitHub) | browser or GitLab token |
| Codeberg | `git push codeberg main --tags` after creating the repo (see kitchen MIRRORS.md commands) | CODEBERG_TOKEN |
| Bitbucket | create repo in workspace nbkdevs, push | Bitbucket app password |
| SourceForge "Massar Moyenne Calculator" | Upload `releases/*.apk`, `extensions/dist/*.zip`, `listings/html/moyenne-calculator.html`, the .vsix; Website = https://waliyemassar.com/ | SourceForge login |
