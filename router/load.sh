#!/usr/bin/env bash
# smart-router loader. Resolves skills from the local vendored library. No network, ever.
# Usage: load.sh <id>...        print each skill's SKILL.md path (exit 2 if any is missing)
#        load.sh --find <word>  search the index
#        load.sh --domain <d>   print one domain section of INDEX.md
#        load.sh --list-loaded  list the installed skill folders
#        load.sh --all          verify all 192 vendored skills and print their paths
#        load.sh --install-all  copy all 192 into this tool's skills folder (needs a reload)
[ -n "${BASH_VERSION:-}" ] || { echo "Run with bash: bash $0" >&2; exit 1; }
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TSV="$HERE/index.tsv"; IDX="$HERE/INDEX.md"
# library location: .library-path pointer (smart-mode install) > repo layout (<root>/skills) > installed layout (siblings of smart-router/)
if [ -f "$HERE/.library-path" ]; then
  LIB="$(cat "$HERE/.library-path")"
  [ -d "$LIB" ] || { echo "! library not found at $LIB (recorded in .library-path). The project folder moved; reinstall or fix .library-path." >&2; exit 2; }
elif [ -d "$HERE/../skills" ]; then LIB="$HERE/../skills"; else LIB="$(dirname "$HERE")"; fi

if [ "${1:-}" = "--all" ] || [ "${1:-}" = "--install-all" ]; then
  mode="$1"; ids=(); missing=0; total=0
  while IFS= read -r id; do [ -n "$id" ] && ids+=("$id"); done < <(awk -F'\t' 'NR>1{print $1}' "$TSV")
  for id in "${ids[@]:-}"; do
    [ -n "$id" ] || continue
    total=$((total+1))
    [ -f "$LIB/$id/SKILL.md" ] || { echo "! $id: missing from the library" >&2; missing=$((missing+1)); }
  done
  [ "$missing" -eq 0 ] || { echo "! $missing skill(s) missing; nothing was copied." >&2; exit 2; }
  if [ "$mode" = "--install-all" ]; then
    D="$(dirname "$HERE")"
    if [ "$LIB" = "$D" ]; then
      echo "Skills are already installed next to the router in $D. Nothing to copy."
    else
      for id in "${ids[@]:-}"; do [ -n "$id" ] || continue; [ -d "$D/$id" ] || cp -R "$LIB/$id" "$D/$id"; done
      echo "Copied $total skills into $D. They are not registered in the running session yet."
      echo "To register them: Gemini CLI / Antigravity CLI: /skills reload"
      echo "Nothing was closed or restarted. Until then, read skills from $LIB/<id>/SKILL.md."
    fi
  else
    for id in "${ids[@]:-}"; do [ -n "$id" ] || continue; echo "$id  $LIB/$id/SKILL.md"; done
  fi
  exit 0
fi
case "${1:-}" in
  ""|-h|--help) sed -n 2,8p "$0"; exit 0;;
  --find) shift; [ $# -ge 1 ] || { echo "need a word" >&2; exit 1; }; out="$({ for w in "$@"; do grep -i -- "$w" "$IDX" || true; done; } | grep -v '^#' | awk '!seen[$0]++')" || true; if [ -n "$out" ]; then printf '%s\n' "$out"; else echo "no match"; fi; exit 0;;
  --domain) shift; [ "$#" -eq 1 ] || { echo "usage: load.sh --domain <domain>" >&2; exit 1; }; out=$(awk -v d="[$1]" 'index($0,"## "d)==1{p=1;print;next} /^## /{p=0} p' "$IDX"); if [ -n "$out" ]; then printf '%s\n' "$out"; else echo "no such domain"; fi; exit 0;;
  --list-loaded) for d in "$LIB"/*/; do [ -d "$d" ] || continue; b="${d%/}"; b="${b##*/}"; [ "$b" = smart-router ] || printf '%s\n' "$b"; done | sort; exit 0;;
esac
rc=0
for id in "$@"; do
  if [[ ! "$id" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "! invalid skill id: $id" >&2; rc=2; continue
  fi
  if [ -f "$LIB/$id/SKILL.md" ]; then
    lic=$(awk -F'\t' -v id="$id" '$1==id{print $6; exit}' "$TSV")
    flags=$(awk -F'\t' -v id="$id" '$1==id{print $7; exit}' "$TSV")
    echo "$id  [$lic]  $LIB/$id/SKILL.md"
    [ "${flags:-0}" = "0" ] || echo "  WARNING: $id had $flags automated scan hit(s). Tell the user and ask before running its scripts."
  else
    echo "! $id: not in the library" >&2; rc=2
  fi
done
exit $rc
