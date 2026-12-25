# Third-party skills

These skills come from other projects. Each keeps its licence file in its folder, and its
`metadata.upstream` points at the source. Everything else in this repo is MIT (see `LICENSE`).

| Skill | Source | Licence | Changes here |
|---|---|---|---|
| `code-reviewer` | https://github.com/alirezarezvani/claude-skills/tree/main/engineering-team/skills/code-reviewer | MIT (`LICENSE`) | Upstream at commit 40b19f35dbeb989f87fae219f700cbc7af635a61, unchanged apart from the frontmatter (quotes removed from `name`, `license` and `metadata` added), the upstream licence file added, and two fixes in `scripts/review_report_generator.py`: it reads the quality checker's per-file `smells`/`solid_violations` (it expected an `issues` list, so it dropped every finding and approved), and a failed analysis gives the verdict `unavailable` instead of an approval; `scripts/pr_analyzer.py` reads staged changes per file when the branch diff is empty (it listed them but found no lines); `scripts/code_quality_checker.py` counts JavaScript/TypeScript function parameters (it always got 0 or 1). |
| `docker-expert` | https://github.com/carlrannaberg/claudekit/blob/main/src/agents/infrastructure/infrastructure-docker-expert.md | MIT (`LICENSE`) | Made into a skill from claudekit's subagent file; one line naming Claude Code's tools made agent-neutral. Frontmatter reduced to the standard keys (`category`, `color`, `displayName` dropped); upstream licence added. |
| `frontend-design` | https://github.com/anthropics/skills/tree/main/skills/frontend-design | Apache-2.0 (`LICENSE.txt`) | An older version of the upstream skill. Frontmatter: `license` set to the SPDX id, `metadata` added. |
| `react-best-practices` | https://github.com/vercel-labs/agent-skills/tree/main/skills/react-best-practices | MIT (`LICENSE`) | An older version of the upstream skill. Frontmatter: `version`, `author`, `tags`, `dependencies` moved into `metadata` or dropped. Upstream bundles no licence file; `LICENSE` holds the MIT text its SKILL.md and README declare. |
| `security-best-practices` | https://github.com/openai/skills/tree/main/skills/.curated/security-best-practices | Apache-2.0 (`LICENSE.txt`) | An older version of the upstream skill. Frontmatter: quotes removed, `author` moved into `metadata`, `license` added. |
