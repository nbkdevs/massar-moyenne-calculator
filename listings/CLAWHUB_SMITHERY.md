# ClawHub and Smithery

## ClawHub (agent skill)
- Skill folder: `skills/massar-moyenne/` (SKILL.md + LICENSE), instruction-only, version 1.0.0, homepage https://waliyemassar.com/.
- Body anchor: "Massar Service" (dofollow on ClawHub).
- Publish (after OK, needs a ClawHub token): `npx clawhub publish skills/massar-moyenne --slug massar-moyenne --version 1.0.0`

## Smithery (MCP server)
- Package `packages/mcp` → npm `massar-moyenne-mcp` (publish after `massar-moyenne`), stdio, `smithery.yaml` included.
- Tools: weighted_average, bac_average, required_national, check_student_code, school_calendar.
- Smithery listing: add the GitHub repo (base directory `packages/mcp`) in the Smithery dashboard, homepage https://waliyemassar.com/.
- Smithery also accepts the SKILL.md as a skill listing if MCP hosting is not wanted.
