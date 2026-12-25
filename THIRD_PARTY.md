# Third-party skills

These skills come from other projects. Each keeps its licence file in its folder, and its
`metadata.upstream` points at the source. Everything else in this repo is MIT (see `LICENSE`).

| Skill | Source | Licence | Changes here |
|---|---|---|---|
| `code-reviewer` | https://github.com/alirezarezvani/claude-skills/tree/main/engineering-team/skills/code-reviewer | MIT (`LICENSE`) | An older version of the upstream skill. Frontmatter reduced to the standard keys; upstream licence added. |
| `docker-expert` | https://github.com/carlrannaberg/claudekit/blob/main/src/agents/infrastructure/infrastructure-docker-expert.md | MIT (`LICENSE`) | Made into a skill from claudekit's subagent file (whitespace changes only). Frontmatter reduced to the standard keys (`category`, `color`, `displayName` dropped); upstream licence added. |
| `frontend-design` | https://github.com/anthropics/skills/tree/main/skills/frontend-design | Apache-2.0 (`LICENSE.txt`) | An older version of the upstream skill. Frontmatter: `license` set to the SPDX id, `metadata` added. |
| `react-best-practices` | https://github.com/vercel-labs/agent-skills/tree/main/skills/react-best-practices | MIT (`LICENSE`) | An older version of the upstream skill. Frontmatter: `version`, `author`, `tags`, `dependencies` moved into `metadata` or dropped. Upstream bundles no licence file; `LICENSE` holds the MIT text its SKILL.md and README declare. |
| `security-best-practices` | https://github.com/openai/skills/tree/main/skills/.curated/security-best-practices | Apache-2.0 (`LICENSE.txt`) | An older version of the upstream skill. Frontmatter: quotes removed, `author` moved into `metadata`, `license` added. |
