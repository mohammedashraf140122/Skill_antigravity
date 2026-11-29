# How the skills were chosen

"Best skills in the world" cannot be proven. This is a curated set with a stated method: 200 candidates selected, 192 shipped after license clearance.

## Method
1. Cloned 24 source repos (official vendor repos, popular community collections, and one aggregator used for discovery only). About 1,900 skills were indexed.
2. Dropped: skills for other stacks (Java, .NET, PHP, Unity, etc.), business and marketing skills, duplicates across repos, and anything in a repo with no license that was not a clear vendor repo.
3. Ranked by: official or well-known source, repo popularity, description clarity, no bundled scripts where possible, no scan hits.
4. Picked per domain by hand to avoid overlap (one best skill per job), with quotas per domain.
5. Pinned every skill to the commit that was current on 2026-11-25. On 2026-11-28 the candidates were vendored into this repo at those exact commits, each with its license file and attribution.
6. License clearance: 8 candidates were excluded because their terms do not permit redistributing full copies (7 with no license anywhere in the source repo, 1 under Figma Developer Terms). They are listed with reasons in `THIRD_PARTY.md`. Only licensed skills ship.

## Reviewed vs not reviewed
Done for all 200 candidates: metadata check (name, description, folder layout), license file detection, an automated scan of SKILL.md and bundled scripts for risky patterns (pipe-to-shell, base64 decode, rm -rf on root paths, prompt-injection phrases, credential paths), and an install test.
Done by hand: the 17 skills that had scan hits. All were documentation examples (security training material, install instructions), not behavior. The router prints a warning when it loads one of these.
NOT done: a line-by-line read of every skill and every script. Quality ranking leans on source reputation and descriptions, not on running each skill. Treat the list as a strong shortlist, not a guarantee.

## Known gaps
- Color, imagery and naming have thin coverage: there are few good open skills for them. They are covered inside the UI/UX and research bundles.
- Removing AI watermarks and provenance marks was left out on purpose.
- Few skills target Nest.js, MongoDB-with-Mongoose or Express specifically. `nestjs-expert` and `nodejs-backend-patterns` cover the Node side.
- Eight candidates were excluded at vendoring time for license reasons (see THIRD_PARTY.md). Some other popular skills were excluded during selection for the same reason (for example claudekit-skills has no license file and no clear vendor behind it).

## Updating
Re-run the research, diff the new commits against `manifest.tsv`, read the changes, then re-vendor. Do not auto-update.
