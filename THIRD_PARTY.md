# Third-party sources

Every skill here belongs to its author. All 192 skills are vendored in `skills/` at the pinned commit, each with its license file and a `SOURCE.txt`. Nothing is downloaded at install time.

| Source repo | Stars (checked 2026-11-25) | Pinned commit | Skills used | Licenses seen |
|---|---|---|---|---|
| https://github.com/wshobson/agents | 42877 | c96b5f6552 | 51 | MIT |
| https://github.com/jeffallan/claude-skills | 12515 | d98d06edb5 | 31 | MIT |
| https://github.com/alirezarezvani/claude-skills | 30457 | ea7b5ab8da | 19 | MIT |
| https://github.com/github/awesome-copilot | 41548 | 93fc8b9ee3 | 16 | Apache-2.0, MIT |
| https://github.com/addyosmani/agent-skills | 120331 | e997ac5b9a | 15 | MIT |
| https://github.com/obra/superpowers | 326230 | 22f0b463e7 | 13 | MIT |
| https://github.com/anthropics/skills | 200242 | e4bb5d960d | 10 | Apache-2.0 |
| https://github.com/trailofbits/skills | 8421 | 149d7b21f4 | 7 | CC-BY-SA-4.0 |
| https://github.com/awslabs/agent-plugins | 950 | c829ec19d5 | 6 | Apache-2.0 |
| https://github.com/openai/skills | 29121 | 49f948faa9 | 5 | Apache-2.0 |
| https://github.com/nextlevelbuilder/ui-ux-pro-max-skill | 153985 | 8db3633881 | 4 | Apache-2.0, MIT |
| https://github.com/mongodb/agent-skills | 207 | 180d6a3386 | 2 | Apache-2.0 |
| https://github.com/supabase/agent-skills | 3136 | c9be0e931b | 2 | MIT |
| https://github.com/docker/skills | 652 | 5cf37e721e | 2 | Apache-2.0 |
| https://github.com/getsentry/skills | 1201 | a582c51ee2 | 2 | Apache-2.0, CC-BY-SA-4.0 |
| https://github.com/cloudflare/skills | 3451 | ff191de7d9 | 1 | Apache-2.0 |
| https://github.com/firebase/agent-skills | 530 | 99954a3089 | 1 | Apache-2.0 |
| https://github.com/neondatabase/agent-skills | 119 | d3601d9e1f | 1 | Apache-2.0 |
| https://github.com/prisma/skills | 80 | a6f192959c | 1 | MIT |
| https://github.com/redis/agent-skills | 177 | 74708dab4b | 1 | MIT |
| https://github.com/hashicorp/agent-skills | 940 | 5e30fa5c86 | 1 | MPL-2.0 |
| https://github.com/shadcn-ui/ui | 129050 | 055aa6b783 | 1 | MIT |

## Excluded for license reasons

These 8 candidates from the original 200-skill selection were NOT vendored, because their terms do not permit redistributing full copies:

| Skill | Source | Reason |
|---|---|---|
| better-auth-best-practices | better-auth/skills @ 20c9e88a5c00 | No license file anywhere in the repo at the pinned commit or at current HEAD |
| doc-coauthoring | anthropics/skills @ e4bb5d960d87 | No LICENSE.txt for this skill at the pinned commit or at current HEAD; the repo README opens only "many" skills and names others |
| vercel-composition-patterns | vercel-labs/agent-skills @ 5a37a6329fba | No license file anywhere in the repo at the pinned commit (which is current HEAD) |
| vercel-react-best-practices | vercel-labs/agent-skills @ 5a37a6329fba | Same as above |
| vercel-react-native-skills | vercel-labs/agent-skills @ 5a37a6329fba | Same as above |
| vercel-react-view-transitions | vercel-labs/agent-skills @ 5a37a6329fba | Same as above |
| web-design-guidelines | vercel-labs/agent-skills @ 5a37a6329fba | Same as above |
| figma-implement-design | openai/skills @ 49f948faa925 | Figma Developer Terms grant use only to build/test Figma integrations; they do not permit redistribution |

Their jobs stay covered by licensed skills already in the set (auth-implementation-patterns, react-expert, nextjs-developer, nextjs-app-router-patterns, frontend-design, web-design-reviewer, ui-ux-pro-max, the docs bundle). If a source adds a license later, the skill can be re-vendored at that licensed commit.
