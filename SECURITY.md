# Security

## Reporting a vulnerability

Please use [GitHub private vulnerability reporting](https://github.com/mohammedashraf140122/gemini-antigravity-skills/security/advisories/new) to report a security issue in this repository. Do not open a public issue containing exploit details. If private reporting is unavailable, contact the maintainer through the email listed on the GitHub profile.

For vulnerabilities in a vendored skill, also notify its original maintainers using the source repository in `ATTRIBUTION.md`.

## Security notes

A skill is instructions plus optional scripts that your agent runs with your access. A bad skill can leak files or run harmful commands.

- Every skill is pinned to a commit and vendored in this repo. Nothing is downloaded at install time or at runtime, so nothing changes under you without a deliberate update.
- The router prints a warning for skills whose automated scan found risky patterns (pipe-to-shell, base64, and so on). For those, it asks before running any script from the skill.
- Do not run scripts bundled in a skill without reading them first.
- Skills that fetch web pages can meet prompt injection from page content. Keep file and network access narrow in sensitive projects.
- Report problems to the skill's original repo (see ATTRIBUTION.md), and to this repo for the installer or router.
