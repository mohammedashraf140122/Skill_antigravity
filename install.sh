#!/usr/bin/env bash
# Installs the smart-router and vendored skills for Gemini CLI and Antigravity.
# Everything is copied from this folder (skills/); nothing is downloaded.
[ -n "${BASH_VERSION:-}" ] || { echo "Run with bash: bash $0" >&2; exit 1; }
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$ROOT/skills"
MANIFEST="$ROOT/manifest.tsv"
LEGACY_IDS="$ROOT/legacy/removed-skill-ids.txt"

usage() {
cat <<'EOF'
Usage: bash ./install.sh [options]

Installs the smart-router and all 192 vendored skills for Gemini CLI and Antigravity.
Everything is local: the skills ship inside this project, nothing downloads.

Selection (default: --all):
  --all           all 192 skills
  --bundle NAME   one bundle from bundles/ (frontend, backend, security, ...)
  --skill ID      install one skill (repeatable)
  --smart         router only (lowest token use; it loads skills from this folder on demand)

Options:
  --project       install into the current project (.agents/skills), shared by both tools
  --force         overwrite a skill that is already installed
  --prune-managed remove old skills from this library that are not selected
  --dry-run       show what would be installed, change nothing
  --list          list bundles and exit
EOF
}

if [ "${1:-}" = "--list" ]; then
  for f in "$ROOT"/bundles/*.txt; do printf '%-16s %s skills\n' "$(basename "$f" .txt)" "$(wc -l <"$f" | tr -d ' ')"; done
  exit 0
fi
case "${1:-}" in -h|--help) usage; exit 0;; esac

[ -d "$SKILLS_DIR" ] || { echo "skills/ folder missing; the library is incomplete. Re-download the project." >&2; exit 1; }
[ -f "$ROOT/router/SKILL.md" ] || { echo "router/ folder missing; the library is incomplete. Re-download the project." >&2; exit 1; }

IDS=(); PROJECT=0; FORCE=0; DRY=0; SMART=0; PRUNE_MANAGED=0
while [ $# -gt 0 ]; do
  case "$1" in
    --smart)   SMART=1; shift;;
    --bundle)  [ -n "${2:-}" ] || { echo "--bundle needs a name" >&2; exit 1; }
               f="$ROOT/bundles/$2.txt"; [ -f "$f" ] || { echo "Unknown bundle: $2" >&2; exit 1; }
               while IFS= read -r l; do [ -n "$l" ] && IDS+=("$l"); done <"$f"; shift 2;;
    --skill)   [ -n "${2:-}" ] || { echo "--skill needs an id" >&2; exit 1; }
               IDS+=("$2"); shift 2;;
    --all)     shift;;
    --project) PROJECT=1; shift;;
    --force)   FORCE=1; shift;;
    --prune-managed) PRUNE_MANAGED=1; shift;;
    --dry-run) DRY=1; shift;;
    *) echo "Unknown option: $1" >&2; usage; exit 1;;
  esac
done
[ "$PRUNE_MANAGED" = 0 ] || [ -f "$MANIFEST" ] || { echo "manifest.tsv missing; cannot safely prune." >&2; exit 1; }
[ "$PRUNE_MANAGED" = 0 ] || [ -f "$LEGACY_IDS" ] || { echo "legacy skill list missing; cannot safely prune." >&2; exit 1; }
if [ "$SMART" = 0 ] && [ ${#IDS[@]} -eq 0 ]; then # default: all 192
  while IFS= read -r l; do [ -n "$l" ] && IDS+=("$l"); done <"$ROOT/bundles/all.txt"
fi

# unique ids, keep order
declare -A SEEN=(); UNIQ=()
for i in "${IDS[@]:-}"; do
  [ -n "$i" ] || continue
  [[ "$i" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "Invalid skill id: $i" >&2; exit 1; }
  [ -z "${SEEN[$i]:-}" ] && { SEEN[$i]=1; UNIQ+=("$i"); }
done

# Build the allowlist of skill IDs this project has installed, including the
# eight IDs from its previous 200-skill release. Pruning never touches any
# other directory in the destination.
MANAGED_IDS=()
if [ "$PRUNE_MANAGED" = 1 ]; then
  declare -A MANAGED_SEEN=()
  while IFS=$'\t' read -r id rest; do
    [ "$id" = "id" ] && continue
    [ -n "$id" ] || continue
    [[ "$id" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "Invalid id in manifest: $id" >&2; exit 1; }
    if [ -z "${MANAGED_SEEN[$id]:-}" ]; then MANAGED_SEEN[$id]=1; MANAGED_IDS+=("$id"); fi
  done < "$MANIFEST"
  while IFS= read -r id; do
    [ -n "$id" ] || continue
    [[ "$id" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "Invalid id in legacy list: $id" >&2; exit 1; }
    if [ -z "${MANAGED_SEEN[$id]:-}" ]; then MANAGED_SEEN[$id]=1; MANAGED_IDS+=("$id"); fi
  done < "$LEGACY_IDS"
fi

# Verify the vendored copies BEFORE copying anything. All-or-nothing: if any
# skill is missing or incomplete, install nothing and fail loudly.
missing=0
for id in "${UNIQ[@]:-}"; do
  [ -n "$id" ] || continue
  if [ ! -f "$SKILLS_DIR/$id/SKILL.md" ]; then echo "! $id: missing or incomplete in skills/" >&2; missing=$((missing+1)); fi
done
[ "$missing" -eq 0 ] || { echo "! $missing skill(s) missing; nothing was installed." >&2; exit 2; }

if [ "$PROJECT" = 1 ]; then DESTS=(".agents/skills")
else
  [ -n "${HOME:-}" ] || { echo "! HOME is not set. Set HOME, or use --project to install into the current folder." >&2; exit 1; }
  # Gemini CLI and Antigravity use separate global skill directories.
  DESTS=("$HOME/.gemini/skills" "$HOME/.gemini/config/skills")
fi
ok=0; skipped=0; pruned=0

install_dir() { # src dest name
  if [ -d "$2/$3" ] && [ -f "$2/$3/SKILL.md" ] && [ "$FORCE" = 0 ]; then echo "- $3: already installed (use --force)"; return 1; fi
  if [ "$DRY" = 1 ]; then echo "would install $3 -> $2/$3"; return 0; fi
  target="$2/$3"
  if ! rm -rf -- "$target"; then echo "! cannot replace $target" >&2; return 3; fi
  if ! mkdir -p "$target"; then echo "! cannot create $target" >&2; return 3; fi
  if ! cp -R "$1/." "$target/"; then echo "! cannot copy skill files into $target" >&2; return 3; fi
  echo "+ $3 -> $2/$3"
}

for DEST in "${DESTS[@]}"; do
  if [ "$DRY" = 0 ]; then
    mkdir -p "$DEST" 2>/dev/null || { echo "! cannot create $DEST. Check permissions, or use --project to install into the current folder." >&2; exit 3; }
  fi
  if [ "$PRUNE_MANAGED" = 1 ]; then
    for id in "${MANAGED_IDS[@]:-}"; do
      [ -n "$id" ] || continue
      [ -z "${SEEN[$id]:-}" ] || continue
      stale="$DEST/$id"
      if [ -d "$stale" ] && [ -f "$stale/SKILL.md" ]; then
        if [ "$DRY" = 1 ]; then echo "would remove stale managed skill $stale"; pruned=$((pruned+1))
        else
          if ! rm -rf -- "$stale"; then echo "! cannot remove stale managed skill $stale" >&2; exit 3; fi
          echo "- removed stale managed skill $stale"; pruned=$((pruned+1))
        fi
      fi
    done
  fi
  if install_dir "$ROOT/router" "$DEST" "smart-router"; then ok=$((ok+1)); else
    result=$?
    if [ "$result" -eq 1 ]; then skipped=$((skipped+1)); else exit "$result"; fi
  fi
  # smart mode: point each installed router at this project's vendored library
  if [ "$SMART" = 1 ] && [ "$DRY" = 0 ] && [ -d "$DEST/smart-router" ]; then printf '%s\n' "$SKILLS_DIR" > "$DEST/smart-router/.library-path"; fi
  for id in "${UNIQ[@]:-}"; do
    [ -n "$id" ] || continue
    if install_dir "$SKILLS_DIR/$id" "$DEST" "$id"; then ok=$((ok+1)); else
      result=$?
      if [ "$result" -eq 1 ]; then skipped=$((skipped+1)); else exit "$result"; fi
    fi
  done
done

echo
if [ "$DRY" = 1 ]; then
  echo "Dry run: $ok would be installed, $skipped skipped, $pruned managed skills would be removed."
  if [ "$PROJECT" = 1 ]; then echo "Target: .agents/skills (shared by Gemini CLI and Antigravity)";
  else echo "Targets: $HOME/.gemini/skills (Gemini CLI) and $HOME/.gemini/config/skills (Antigravity)"; fi
  exit 0
fi
echo "Done: $ok installed, $skipped skipped."
if [ "$PRUNE_MANAGED" = 1 ]; then echo "Managed skills pruned: $pruned"; fi
if [ "$PROJECT" = 1 ]; then echo "Target: .agents/skills (shared by Gemini CLI and Antigravity)";
else echo "Targets: $HOME/.gemini/skills (Gemini CLI) and $HOME/.gemini/config/skills (Antigravity)"; fi
echo "Gemini CLI / Antigravity CLI: run /skills reload or start a new conversation. Antigravity App/IDE: check the Customizations menu."
if [ "$SMART" = 1 ]; then
  echo "Smart mode: only the router is registered. It reads the other 192 skills from $SKILLS_DIR on demand, so keep this folder."
fi
