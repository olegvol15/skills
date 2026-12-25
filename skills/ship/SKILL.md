---
name: ship
description: Take local changes all the way to an open pull request - branch, checks, commit, push, PR, CI status - and clean up after the user merges. Use when the user says ship it, open a PR for this, or asks to get changes onto the main branch. Also use for post-merge cleanup.
compatibility: Needs a terminal with git and the GitHub CLI (gh) signed in
metadata:
  surface: "agent"
---

# Ship

Every change lands through a pull request. The user merges; this skill never merges unless asked.

## Steps

1. **Look at the state:** `git status --short`, `git branch --show-current`, the default branch
   (`gh repo view --json defaultBranchRef -q .defaultBranchRef.name`), and whether the branch
   already has a PR (`gh pr view --json number,url,state`).
2. **Branch.** If on the default branch, create a branch from it, up to date:
   `git switch <default> && git pull --ff-only && git switch -c <type>/<short-name>`, where
   `<type>` is the conventional commit type (`feat/search-box`, `docs/readme`). Uncommitted
   changes come along. If already on a feature branch, keep it.
3. **Check.** Run the repo's checks as its `AGENTS.md`/`CLAUDE.md` describes (tests, linters,
   formatters). Stop and report if anything fails.
4. **Commit** with the `commit` skill. Split unrelated changes into separate commits or PRs.
5. **Push:** `git push -u origin <branch>`.
6. **Open the PR** if none exists: write the title and body with the `pr-description` skill and
   run `gh pr create --base <default> --head <branch> --title ... --body-file -`. If a PR exists,
   the push updates it; say so.
7. **Status.** Report the PR URL and the current checks (`gh pr checks <n>`). Don't block on long
   waits; if checks are pending, say so and offer to check again, or to run `address-review` once
   reviewers have commented.

## After the user merges

When the user says the PR is merged:
1. Confirm, and note the PR's head commit:
   `gh pr view <n> --json state,headRefOid -q '.state + " " + .headRefOid'`.
2. `git switch <default> && git pull --ff-only && git fetch --prune`
3. Delete the local branch only if its tip is that head commit
   (`git rev-parse <branch>` equals `headRefOid`): then every commit on it is on GitHub, and
   `git branch -D <branch>` is safe (a squash merge makes `-d` refuse). If the branch has newer
   local commits, leave it and tell the user which commits aren't in the PR.
4. Show `git log --oneline -3` so the user sees the merged commit.

## Never

- push to the default branch, force-push, or rewrite published history
- merge, close or approve PRs without being asked
- skip failing checks or resolve review threads to make a PR look green
