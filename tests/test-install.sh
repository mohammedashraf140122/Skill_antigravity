#!/usr/bin/env bash
# Local integration checks for install.sh and the router loader. No network.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
assert_file() { [ -f "$1" ] || fail "expected file: $1"; }

# A normal user install populates both products' global discovery locations.
HOME="$TMP/global" bash "$ROOT/install.sh" --skill react-expert >/dev/null
for dest in "$TMP/global/.gemini/skills" "$TMP/global/.gemini/config/skills"; do
  assert_file "$dest/smart-router/SKILL.md"
  assert_file "$dest/react-expert/SKILL.md"
done
repeat_install="$(HOME="$TMP/global" bash "$ROOT/install.sh" --skill react-expert)"
printf '%s\n' "$repeat_install" | grep -q 'Done: 0 installed, 4 skipped' || fail "existing skills were not skipped safely"
forced_install="$(HOME="$TMP/global" bash "$ROOT/install.sh" --force --skill react-expert)"
printf '%s\n' "$forced_install" | grep -q 'Done: 4 installed, 0 skipped' || fail "--force did not replace both targets"

# Workspace installation uses the interoperable location discovered by both.
mkdir -p "$TMP/project"
(cd "$TMP/project" && HOME="$TMP/project-home" bash "$ROOT/install.sh" --project --skill react-expert >/dev/null)
assert_file "$TMP/project/.agents/skills/smart-router/SKILL.md"
assert_file "$TMP/project/.agents/skills/react-expert/SKILL.md"

# Smart mode registers only the router and gives both copies the local library path.
HOME="$TMP/smart" bash "$ROOT/install.sh" --smart >/dev/null
for dest in "$TMP/smart/.gemini/skills" "$TMP/smart/.gemini/config/skills"; do
  assert_file "$dest/smart-router/SKILL.md"
  assert_file "$dest/smart-router/.library-path"
  [ ! -e "$dest/react-expert/SKILL.md" ] || fail "smart mode copied the full skill"
done

# Pruning removes only skills owned by this library, including the eight IDs
# excluded from the current release, while leaving unrelated skills untouched.
for dest in "$TMP/prune/.gemini/skills" "$TMP/prune/.gemini/config/skills"; do
  mkdir -p "$dest/react-expert" "$dest/vercel-react-best-practices" "$dest/my-own-skill"
  touch "$dest/react-expert/SKILL.md" "$dest/vercel-react-best-practices/SKILL.md" "$dest/my-own-skill/SKILL.md"
done
HOME="$TMP/prune" bash "$ROOT/install.sh" --smart --prune-managed --force >/dev/null
for dest in "$TMP/prune/.gemini/skills" "$TMP/prune/.gemini/config/skills"; do
  assert_file "$dest/smart-router/SKILL.md"
  assert_file "$dest/smart-router/.library-path"
  assert_file "$dest/my-own-skill/SKILL.md"
  [ ! -e "$dest/react-expert" ] || fail "prune retained an old library skill"
  [ ! -e "$dest/vercel-react-best-practices" ] || fail "prune retained a legacy excluded skill"
done

# Dry-run must plan all 193 entries at both global destinations without copying.
dry_run="$(HOME="$TMP/dry-run" bash "$ROOT/install.sh" --dry-run)"
planned="$(printf '%s\n' "$dry_run" | grep -c '^would install ' || true)"
[ "$planned" -eq 386 ] || fail "expected 386 global dry-run entries, got $planned"
printf '%s\n' "$dry_run" | grep -q 'Targets: .*Gemini CLI.*Antigravity' || fail "dual-target summary missing"

# Reject path-like skill IDs before they can affect install destinations.
if HOME="$TMP/unsafe" bash "$ROOT/install.sh" --skill ../outside >/dev/null 2>&1; then
  fail "accepted a path-like skill id"
fi

# The loader verifies the whole vendored set and supports indexed lookup.
all_count="$(bash "$ROOT/router/load.sh" --all | wc -l | tr -d ' ')"
[ "$all_count" -eq 192 ] || fail "expected 192 loader entries, got $all_count"
testing_domain="$(bash "$ROOT/router/load.sh" --domain testing)" || fail "domain lookup failed"
printf '%s\n' "$testing_domain" | grep '^## \[testing\]' >/dev/null || fail "domain lookup failed"
if bash "$ROOT/router/load.sh" ../outside >/dev/null 2>&1; then
  fail "router accepted a path-like skill id"
fi

echo "PASS: installer and router integration checks"
