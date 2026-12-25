---
name: status
description: Summarize where a project stands - latest release, what landed since it, open PRs, local work in progress, and the next step. Use when the user asks where are we, what's shipped, what's next, or wants changelog data.
compatibility: Needs a terminal with git and the GitHub CLI (gh) signed in
metadata:
  surface: "agent"
---

# Status

Collect (run `git fetch --tags -q` first; `<default>` is the default branch):
- latest release: `git describe --tags --abbrev=0 origin/<default>` (no tags: say so)
- unreleased commits: `git log --oneline <tag>..origin/<default>`, grouped by conventional type
  (feat, fix, others); if there is a `CHANGELOG.md`, compare with it to spot missing entries
- open PRs: `gh pr list --json number,title,headRefName,isDraft`, plus `gh pr checks <n> --required`
- local state: current branch, `git status --short`, commits not pushed
- next step: the current plan, if there is one (a roadmap or TODO in the repo, or the agent's
  plan); else suggest one from the open PRs and local work

Report as four short sections: Released, Unreleased, Open PRs, Next. One line per item, no commit
hashes unless asked. Don't change anything.
