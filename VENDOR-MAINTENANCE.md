# Vendored skill maintenance

Vendored skills are snapshots pinned to upstream commits. They are not updated
by Dependabot, and changes must preserve each author's license and attribution.

## Quarterly review

For each skill selected for review:

1. Read its `SOURCE.txt` and find the current upstream repository and pinned
   commit in `manifest.tsv` or `manifest.json`.
2. Check the upstream repository for a newer candidate commit. Do not treat an
   upstream change as approved just because it is newer.
3. Review the complete diff from the pinned commit, including scripts and
   referenced resources, for unsafe behavior, prompt-injection changes, and
   compatibility with Gemini CLI and Antigravity.
4. Recheck the upstream license and redistribution terms. If the license or
   terms are unclear or have changed, do not vendor the update until resolved.
5. Update the skill snapshot and its `SOURCE.txt`, license file, `manifest.tsv`,
   `manifest.json`, `ATTRIBUTION.md`, and `CATALOG.md` together. Update bundle
   membership only when the skill's scope has changed.
6. Run the checks in `CONTRIBUTING.md` and include the reviewed source commit,
   license, and any relevant limitations in the pull request.

Review `THIRD_PARTY.md` and `SELECTION.md` before adding a skill. Never replace
the upstream license with this repository's MIT license.
