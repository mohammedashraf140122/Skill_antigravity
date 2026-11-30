# Gemini CLI & Antigravity Skills

[![CI](https://github.com/mohammedashraf140122/gemini-antigravity-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/mohammedashraf140122/gemini-antigravity-skills/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/mohammedashraf140122/gemini-antigravity-skills)](https://github.com/mohammedashraf140122/gemini-antigravity-skills/stargazers)

**192 curated agent skills plus a smart router** for Gemini CLI and Antigravity. Install the complete library in one step, or choose only the skills you need. Every skill is vendored in this repository; installers do not fetch code from the original skill authors' repositories.

## Install directly from GitHub

Recommended: use the Skills CLI for a one-command global install from GitHub, with no manual clone. This installs the router and all 192 skills for Gemini CLI and Antigravity:

```powershell
npx skills add mohammedashraf140122/gemini-antigravity-skills --skill "*" -a gemini-cli -a antigravity -g -y
```

To install only one skill, replace `"*"` with its ID, for example `react-expert`. Browse available IDs in the [full catalog](CATALOG.md). The CLI fetches this public repository for you; it does not download each skill's original upstream repository.

After installation, run `/skills reload` in either CLI or start a new conversation. For Antigravity App/IDE, check **Customizations**.

## Install the complete repository

Alternative: use the bundled Bash installer only when you need its project-scoped, bundle, or low-context `--smart` options. Choose one installer for each skill and destination: using both globally creates duplicate copies, and the `.agents/skills` project location may take priority in some agents.

### Windows PowerShell

Install [Git for Windows](https://git-scm.com/download/win), open PowerShell, and paste this one-liner. It downloads the public repository and runs its installer for both Gemini CLI and Antigravity:

```powershell
$d=Join-Path $env:TEMP ("gemini-antigravity-skills-"+[guid]::NewGuid().ToString("N")); git clone --depth 1 https://github.com/mohammedashraf140122/gemini-antigravity-skills.git $d; if ($LASTEXITCODE -eq 0) { & "$env:ProgramFiles\Git\bin\bash.exe" "$d/install.sh" }
```

### macOS, Linux, or Git Bash

```bash
git clone --depth 1 https://github.com/mohammedashraf140122/gemini-antigravity-skills.git && cd gemini-antigravity-skills && bash ./install.sh
```

The default install copies the smart router and all 192 skills into the user skill folders for both tools. In Gemini CLI, run `/skills reload` or open a new conversation. In Antigravity, open a new conversation or check **Customizations** in the app.

Keep to one install method per scope. The Skills CLI is the recommended global route; use the Bash installer instead for custom modes. If you already installed with Bash, add `--force` when updating those copies.

## Explore the skills

The [full catalog](CATALOG.md) lists every skill, its source, license, and purpose. Here are a few examples:

| Area | Example skills | Use them for |
|---|---|---|
| Frontend | [react-expert](skills/react-expert/SKILL.md), [nextjs-app-router-patterns](skills/nextjs-app-router-patterns/SKILL.md) | React, Next.js, components, state, and performance |
| Browser and testing | [playwright](skills/playwright/SKILL.md), [browser-automation](skills/browser-automation/SKILL.md) | Browser workflows, UI checks, and test automation |
| APIs and data | [api-design-principles](skills/api-design-principles/SKILL.md), [postgres-pro](skills/postgres-pro/SKILL.md) | REST/GraphQL design, SQL, and database tuning |
| Security | [security-review](skills/security-review/SKILL.md), [codeql](skills/codeql/SKILL.md) | Vulnerability reviews and static analysis |
| Cloud | [aws-well-architected-review](skills/aws-well-architected-review/SKILL.md) | AWS architecture and reliability reviews |
| Accessibility | [a11y-audit](skills/a11y-audit/SKILL.md) | WCAG audits and accessibility fixes |

Browse by domain with `bash ./install.sh --list`, or open the [bundle definitions](bundles/). Bundles include `frontend`, `backend`, `security`, `testing`, `cloud`, and `web-fullstack`.

## Choose what to install

Run these commands from the cloned repository in Git Bash, macOS, or Linux:

```bash
bash ./install.sh --smart                         # router only; lowest context use
bash ./install.sh --bundle security               # one domain bundle
bash ./install.sh --skill react-expert --skill playwright
bash ./install.sh --all --project                 # share through .agents/skills in this project
bash ./install.sh --dry-run --bundle frontend     # preview without installing
```

The full install makes every skill available for automatic selection. The low-context `--smart` setup registers only the router, which loads skills when needed; keep the cloned repository because the router reads the local `skills/` directory. Other useful flags are `--force` to replace installed copies and `--prune-managed` to remove only stale skills managed by this project.

## What's included

- **192 skills** across accessibility, architecture, AWS, backend, browser automation, data, databases, DevOps, frontend, research, security, testing, UI/UX, and workflow.
- **Smart router** that matches a task to relevant skills and loads their instructions on demand.
- **Offline Bash installation** from vendored files. It needs no network after the repository has been cloned or downloaded. The optional Skills CLI route fetches this repository from GitHub.
- **Source and license records** for every vendored skill in `CATALOG.md`, `manifest.tsv`, `ATTRIBUTION.md`, and each skill folder.

## Checks and repository security

GitHub Actions runs the installer integration checks on Linux and Windows, validates the skill catalog and license records, and runs ShellCheck. CodeQL scanning uses GitHub's repository-level default setup. Dependabot checks pinned GitHub Actions weekly.

To run the checks locally:

```bash
bash tests/test-install.sh
python3 tests/test-manifest.py
shellcheck install.sh router/load.sh tests/test-install.sh
```

## License

The original project files are licensed under MIT; see [LICENSE](LICENSE). Vendored skills retain their own licenses. Check the per-skill license and attribution in [CATALOG.md](CATALOG.md) before reusing a skill.

For selection criteria, security notes, and contribution guidance, see [SELECTION.md](SELECTION.md), [SECURITY.md](SECURITY.md), and [CONTRIBUTING.md](CONTRIBUTING.md).

