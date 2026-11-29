#!/usr/bin/env python3
"""Validate the vendored library, manifests, bundles, and license records."""

import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKILLS = ROOT / "skills"
MANIFEST_TSV = ROOT / "manifest.tsv"
MANIFEST_JSON = ROOT / "manifest.json"
LEGACY_IDS = ROOT / "legacy" / "removed-skill-ids.txt"
SKILLS_CLI_CONFIG = ROOT / "skills.sh.json"


def fail(message: str) -> None:
    print(f"FAIL: {message}", file=sys.stderr)
    raise SystemExit(1)


def read_tsv() -> list[dict[str, str]]:
    with MANIFEST_TSV.open(encoding="utf-8", newline="") as stream:
        return list(csv.DictReader(stream, delimiter="\t"))


records = read_tsv()
ids = [row["id"] for row in records]
id_set = set(ids)
if len(ids) != len(id_set):
    fail("manifest.tsv contains duplicate skill IDs")
if not ids:
    fail("manifest.tsv is empty")

skills_cli_config = json.loads(SKILLS_CLI_CONFIG.read_text(encoding="utf-8"))
if skills_cli_config.get("paths") != ["./router"]:
    fail("skills.sh.json must register ./router for direct Skills CLI installs")
router_skill = ROOT / "router" / "SKILL.md"
if not router_skill.is_file():
    fail("Skills CLI router path is missing router/SKILL.md")
router_text = router_skill.read_text(encoding="utf-8")
router_frontmatter = re.match(r"\A---\s*\n(.*?)\n---(?:\s|\n)", router_text, re.DOTALL)
if not router_frontmatter or not re.search(r"(?m)^name:\s*['\"]?smart-router(?:['\"]|\s|$)", router_frontmatter.group(1)):
    fail("router/SKILL.md has invalid smart-router frontmatter")

json_records = json.loads(MANIFEST_JSON.read_text(encoding="utf-8"))
json_by_id = {row["id"]: row for row in json_records}
if len(json_by_id) != len(json_records) or set(json_by_id) != id_set:
    fail("manifest.json IDs do not exactly match manifest.tsv")

for row in records:
    skill_id = row["id"]
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", skill_id):
        fail(f"invalid skill ID: {skill_id}")
    for key in ("repo", "commit", "license", "url"):
        if not row.get(key):
            fail(f"{skill_id}: manifest.tsv is missing {key}")
    for key in ("repo", "commit", "license"):
        if json_by_id[skill_id].get(key) != row[key]:
            fail(f"{skill_id}: manifest formats disagree on {key}")

    skill_dir = SKILLS / skill_id
    skill_md = skill_dir / "SKILL.md"
    if not skill_md.is_file():
        fail(f"{skill_id}: missing SKILL.md")
    text = skill_md.read_text(encoding="utf-8")
    frontmatter = re.match(r"\A---\s*\n(.*?)\n---(?:\s|\n)", text, re.DOTALL)
    if not frontmatter:
        fail(f"{skill_id}: malformed SKILL.md frontmatter")
    meta = frontmatter.group(1)
    name = re.search(r"(?m)^name:\s*['\"]?([^'\"\s]+)", meta)
    description = re.search(r"(?m)^description:\s*\S", meta)
    if not name or name.group(1) != skill_id or not description:
        fail(f"{skill_id}: frontmatter name/description mismatch")
    if not (skill_dir / "SOURCE.txt").is_file():
        fail(f"{skill_id}: missing SOURCE.txt")
    if not any(p.is_file() and p.name.upper().startswith(("LICENSE", "COPYING")) for p in skill_dir.iterdir()):
        fail(f"{skill_id}: missing source license file")

skill_dirs = {p.name for p in SKILLS.iterdir() if p.is_dir()}
if skill_dirs != id_set:
    fail(f"skills/ directory set differs from manifest: extra={sorted(skill_dirs-id_set)}, missing={sorted(id_set-skill_dirs)}")

for bundle in (ROOT / "bundles").glob("*.txt"):
    bundle_ids = [line.strip() for line in bundle.read_text(encoding="utf-8").splitlines() if line.strip()]
    if len(bundle_ids) != len(set(bundle_ids)):
        fail(f"{bundle.name}: duplicate IDs")
    unknown = set(bundle_ids) - id_set
    if unknown:
        fail(f"{bundle.name}: unknown IDs {sorted(unknown)}")

all_ids = {line.strip() for line in (ROOT / "bundles" / "all.txt").read_text(encoding="utf-8").splitlines() if line.strip()}
if all_ids != id_set:
    fail("bundles/all.txt does not exactly match the manifest")

legacy_ids = [line.strip() for line in LEGACY_IDS.read_text(encoding="utf-8").splitlines() if line.strip()]
if len(legacy_ids) != len(set(legacy_ids)) or set(legacy_ids) & id_set:
    fail("legacy removed-skill list has duplicates or overlaps the current manifest")
if any(not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", item) for item in legacy_ids):
    fail("legacy removed-skill list contains an invalid ID")

print(f"PASS: {len(ids)} skills, {len(list((ROOT / 'bundles').glob('*.txt')))} bundles, manifests and source licenses are consistent")

