# skills

A library of [Agent Skills](https://agentskills.io): one folder per skill, each with a
`SKILL.md` telling an AI agent how to do one job well. The same skills work in Claude Code,
Codex, Antigravity, and other agents that read the standard, and most of them also in the
claude.ai and ChatGPT apps.

## Use them in an agent

```sh
git clone https://github.com/olegvol15/skills ~/dev/skills
~/dev/skills/install.sh
```

`install.sh` links each skill folder into each agent's skills folder:

| Agent | Folder |
|---|---|
| Claude Code | `~/.claude/skills/` |
| Codex (and other agents that read `~/.agents/skills`) | `~/.agents/skills/` |
| Antigravity CLI and app (`agy`) | `~/.gemini/config/skills/` |

Because they're links, editing a skill in the clone changes it everywhere at once, and a
`git pull` brings in new ones (run `install.sh` again to link them). The script only ever
touches links that point into this repo: a skill folder you made yourself with the same name is
left alone (with a warning). `--list` and `--check` show what's linked without changing anything,
`--uninstall` removes the links.

## Use them in claude.ai, Claude Desktop or ChatGPT

Every skill that doesn't need a terminal is a zip in the
[latest release](https://github.com/olegvol15/skills/releases/tag/latest) (or `make zip` builds
them into `dist/`).

- **claude.ai / Claude Desktop:** Settings › Capabilities: turn on code execution, then under
  Skills, upload the zip and switch the skill on.
- **ChatGPT** (where your plan has Skills): Skills › Upload, and pick the zip.

## Skills

| Skill | What it does | Agents | Web/desktop zip |
|---|---|---|---|
| `address-review` | Triage a PR's review comments, fix the valid ones, reply and resolve | all | no (needs `gh`) |
| `code-reviewer` | Code review with checklists and analysis scripts | all | yes |
| `codebase-design` | Vocabulary and principles for deep modules, seams and testable interfaces | all | yes |
| `commit` | A Conventional Commits commit, following the repo's own rules | all | yes |
| `dependabot-review` | Review a dependency-update PR and recommend merge or hold | all | no (needs `gh`) |
| `diagnosing-bugs` | A phased loop for hard bugs and perf regressions, starting from a red feedback loop | all | yes |
| `docker-expert` | Dockerfiles, image size, container security, Compose | all | yes |
| `domain-modeling` | Sharpen a project's domain language into a `GLOSSARY.md` and ADRs | all | yes |
| `frontend-design` | Distinctive, production-grade frontend interfaces | all | yes |
| `grilling` | Interview you round by round until a plan has no open decisions | all | yes |
| `handoff` | A handoff document so a fresh session can pick up the work | all | no (for agent sessions) |
| `plan-loop` | Codex and agy (in tmux panes) review a plan until clean | Claude Code | no |
| `pr-description` | A PR title and description from the branch's diff | all | yes |
| `pr-loop` | Codex code review on GitHub, fix, repeat until clean | Claude Code | no |
| `prototype` | A throwaway logic demo or UI variants to answer a design question | all | yes |
| `react-best-practices` | React and Next.js performance rules | all | yes |
| `readme-update` | Bring the docs in line with recent changes | all | yes |
| `refactor-propose` | Structural improvements without behavior changes | all | yes |
| `security-best-practices` | Language- and framework-specific security review | all | yes |
| `ship` | Branch, check, commit, push, PR, and clean up after the merge | all | no (needs `gh`) |
| `short` | Answers in at most 3 lines | all | yes |
| `status` | Where a project stands: releases, open PRs, local work, next step | all | no (needs `gh`) |
| `tdd` | Test-first red-green loop with agreed seams and tests worth keeping | all | yes |
| `unit-test-gen` | A test suite for a function or component | all | yes |
| `writing-for-agents` | How to write skills, `AGENTS.md` and other docs agents read | all | yes |

Some skills come from other projects; see [THIRD_PARTY.md](THIRD_PARTY.md) for sources and
licences.

## Add a skill

1. Create `skills/<name>/SKILL.md` (`<name>`: lowercase, digits, hyphens):
   ```markdown
   ---
   name: <name>
   description: What it does, then "Use when ..." with the words a user would say.
   ---

   # Title

   The instructions.
   ```
   Optional keys: `license`, `compatibility` (what it needs, e.g. a terminal with `gh`),
   `allowed-tools`, and `metadata` with:
   - `agents: "claude"` (or `"claude,codex"`): only those agents get it; default all three.
   - `surface: "agent"`: it needs a terminal or other agents, so it gets no web/desktop zip.
   - `upstream: "<url>"`: it comes from another project (also add a `THIRD_PARTY.md` row and keep
     its licence file).
2. Write for any agent: "ask the user", not one agent's tool names. Take the repo's commands
   (tests, linters, commit scopes) from its `AGENTS.md`/`CLAUDE.md`, never hardcode one project.
3. Keep `SKILL.md` under 500 lines; put long material in `references/` and scripts in
   `scripts/`, and say in `SKILL.md` when to read or run them.
4. `make check`, then `./install.sh` to link it.

## License

MIT (see [LICENSE](LICENSE)), except the third-party skills, which keep their own.
