# AGENTS.md

Guidance for agents working in this repo (`CLAUDE.md` links here).

## What this repo is

A public library of Agent Skills, one folder per skill in `skills/`, for Claude Code, Codex,
Antigravity and the claude.ai/ChatGPT apps. `README.md` is the user-facing manual (install, the
skill list, how to add one); keep it in sync, including the skill table.

| Path | What it is |
|---|---|
| `skills/<name>/SKILL.md` | A skill (+ `scripts/`, `references/`, `assets/`) |
| `install.sh` | Links the skills into each agent's folder; `--list`, `--check`, `--uninstall` |
| `scripts/check.sh` | `make check`: `check_skills.py` (the rules below), install.sh self-containment, shellcheck, gitleaks |
| `scripts/zip.sh` | `make zip`: `dist/<name>.zip` per skill without `surface: agent` |
| `THIRD_PARTY.md` | Source, licence and changes of every imported skill |
| `.github/workflows/ci.yml` | The checks on PRs; on `main` also the zips as the rolling `latest` release |

## Rules

- **Frontmatter:** only `name`, `description`, `license`, `compatibility`, `metadata`,
  `allowed-tools`. `name` equals the folder; `description` says what it does and when to use it,
  at most 1024 characters, no `<` or `>`; anything else goes under `metadata` as strings.
  `check_skills.py` reads a simple subset of YAML: one line per key, `metadata` as indented
  `key: "value"` lines.
- **Agent-neutral wording:** no one agent's tool names or paths unless `metadata.agents` limits
  the skill to that agent. Repo-specific commands come from the target repo's
  `AGENTS.md`/`CLAUDE.md`.
- **Third-party skills:** `metadata.upstream`, a `THIRD_PARTY.md` row, and the upstream licence
  file, whatever the licence.
- **install.sh must stay self-contained:** it may not source or run any other file from this
  repo. The dotfiles that install it run it only after checking that it equals `origin/main`'s
  copy; a helper file would skip that check. It also never touches anything but its own links.
- **Public repo:** no names, emails, hostnames, local paths beyond `~`, tokens or anything
  personal, in skills, commits or PRs.

## Workflow

- Never commit to `main`; branch, open a PR, the owner merges. Conventional commit titles
  (`feat(skills): add <name>`, `fix(install): ...`, `docs: ...`).
- Run `make check` before every commit. For `install.sh` changes, also run it against a temp
  `HOME` (`HOME=$(mktemp -d) ./install.sh`) and test `--check`/`--uninstall`.
