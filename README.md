# Gemini CLI & Antigravity Skills

[![CI](https://github.com/mohammedashraf140122/Skill_antigravity/actions/workflows/ci.yml/badge.svg)](https://github.com/mohammedashraf140122/Skill_antigravity/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A self-contained library of 192 curated agent skills for Gemini CLI and Antigravity, plus one smart router that picks the right skills for the task. One command installs everything. Nothing downloads at install time or at runtime: all 192 skills ship inside this repo, vendored in `skills/`.

## Quick start

```bash
git clone https://github.com/mohammedashraf140122/Skill_antigravity.git
cd Skill_antigravity
bash ./install.sh
```

Already have it cloned from https://github.com/mohammedashraf140122/Skill_antigravity? Run the same `bash ./install.sh` inside that folder.

By default this copies the `smart-router` skill and all 192 skills into both global locations: `~/.gemini/skills` for Gemini CLI and `~/.gemini/config/skills` for Antigravity. Use `--project` to install once into `.agents/skills`, which both tools discover in the current project. Run `/skills reload` or start a new conversation in either CLI; in Antigravity App/IDE, check the Customizations menu. Gemini asks before activating a skill.

## How it works

- All 192 skills are installed, so Gemini can match any of them by description. The `smart-router` skill is the brain: at the start of a task it understands the goal, stack and stage, picks every skill the task needs (one, several or many, including any skill that could improve the result), reads only those from disk with `load.sh`, states the plan and one alternative before loading, and chains the skills in order.
- Everything is local. The router's `load.sh` reads from the vendored copies, never from the network. Each skill is pinned to the commit recorded in the manifest, so nothing changes under you without a deliberate update. The selection and review limits are documented in `SELECTION.md`.
- Token cost: with all 192 skills installed, Gemini sees 192 names and descriptions in context (roughly 16k tokens). If you want the low-token setup instead, run `bash ./install.sh --smart`: only the router is registered (about 70 tokens of always-loaded text) and it loads the other 192 skills on demand. In that mode, keep this project folder; the router reads skills from it.

## Requirements

Requires Bash 4 or newer. No git, Python or network needed to install or use the library. On Windows use Git Bash or WSL; macOS's system Bash 3.2 is too old.

## Install options

```bash
bash ./install.sh                  # router + all 192 skills for both tools (default)
bash ./install.sh --smart          # router only for both tools (lowest token use)
bash ./install.sh --bundle frontend
bash ./install.sh --skill react-expert --skill security-review
bash ./install.sh --all --project  # into ./.agents/skills, shared by both tools
bash ./install.sh --list           # list bundles
```

Options: `--force` overwrites a skill, `--dry-run` previews without changing anything, and `--prune-managed` removes stale skill folders owned by this library that are not selected. Pruning leaves unrelated skills alone. For a safe migration from the previous 200-skill release to the low-token router setup, run `bash ./install.sh --smart --force --prune-managed`. The router then reads the 192 current skills from this checkout, so keep this folder.

The installer validates every selected skill before changing any destination. If a selected vendored skill is missing or incomplete, it exits before installing.

Run the offline installer and router integration checks with `bash ./tests/test-install.sh`.
Validate all skill manifests, bundles, source records, and license files with `python ./tests/test-manifest.py`.

GitHub Actions runs the integration tests, ShellCheck, and manifest/license validation on every push and pull request. Dependabot checks pinned GitHub Actions weekly, on Mondays.

## Bundles

Per domain: frontend, backend, architecture, uiux, a11y, research, data, browser, testing, security, database, devops, aws, tokens, workflow, docs. Combined: `web-fullstack` (106), `cloud` (28), `agent-workflow` (30), `all` (192).

## Licensing

Two parts, kept separate:

- **This project** (installer, router, tests, indexes, manifests, GitHub automation/templates, and project documentation) is under the MIT License, copyright Mohammed Ashraf — see `LICENSE`.
- **Each vendored skill** stays under its original author's license, untouched. Every `skills/<id>/` folder contains its license file and a `SOURCE.txt` with the source repo and pinned commit. `ATTRIBUTION.md` lists every skill with its source repo, pinned commit and license.

Only skills whose license permits redistribution are vendored; every skill folder contains its license file. Eight candidates from the original 200-skill selection were excluded because their sources declare no license (7 skills) or their terms do not allow redistribution (figma-implement-design, under Figma Developer Terms). They are listed with reasons in `THIRD_PARTY.md`. See `ATTRIBUTION.md` and `manifest.tsv` for exact per-skill data.

## Notes

- How the skills were chosen and what was and was not reviewed: `SELECTION.md`. Security notes: `SECURITY.md`.
- All 192 skills were vendored from their original repos at the pinned commits and verified complete (192/192 SKILL.md present, license file attached to each).
- The installer never closes or restarts either tool. With `--project`, Gemini CLI requires the workspace to be trusted before it discovers workspace skills.
CI also runs the installer and manifest checks on Windows with Git Bash. See [Releasing](RELEASING.md), [the changelog](CHANGELOG.md), and [vendored skill maintenance](VENDOR-MAINTENANCE.md) for release and update procedures.
