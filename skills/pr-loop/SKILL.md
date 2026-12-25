---
name: pr-loop
description: Open a PR for the current branch (or take its open PR), then loop Codex code review on GitHub → fix → reply in each finding's thread → push → review again until Codex finds nothing (at most 5 rounds), then fix failing CI checks. Use when the user runs /pr-loop, asks for a Codex review loop on a PR, or right after opening a PR (global CLAUDE.md).
compatibility: Claude Code in tmux, with the Codex CLI (and agy for plan-loop); gh signed in to GitHub
metadata:
  agents: "claude"
  surface: "agent"
---

# PR loop: Codex reviews on GitHub, Claude fixes, until clean

The user merges; never merge the PR yourself.

The reviewer is Codex code review, the GitHub app (set up per repo at chatgpt.com/settings/code-review). `~/.claude/skills/pr-loop/codex-github.sh` asks it for a review and waits for it.

## Start

1. In a git repo with a GitHub remote, on a branch that isn't the default one.
2. Commit any uncommitted work first, following the repo's CLAUDE.md (checks, commit style). If a signed commit fails because 1Password is locked, stop and ask the user to unlock it.
3. Push, and open the PR if there is none (`gh pr view --json number,url` to find it). Note the PR number.
4. Make a work folder: `mktemp -d` → `$work`. Keep `$work/ledger.md`: one line per finding so far, `round N · title — path:line · fixed in <sha>` or `· rejected: <reason>`.

## Each round (N = 1..5)

1. The tree must be clean and pushed: Codex reviews the pushed head commit.
2. Get the review, waiting **in the background** (a review takes minutes): `codex-github.sh ask <n>` (comments `@codex review`, unless Codex already has the head commit, e.g. its automatic review of a new PR), then `codex-github.sh wait <n> > $work/review-N.md`. It waits until Codex's summary comment says the review of the head commit finished.
   - Exit 2 (not finished in 20 minutes): in round 1, Codex code review is probably not set up for this repo; stop and tell the user (chatgpt.com/settings/code-review). Later: stop and tell the user. Exit 1: GitHub failed; stop and tell the user.
3. Read `review-N.md`. Its first line says `findings` or `CLEAN`. Findings are listed as `## Finding (comment <id>) — path:line` with Codex's text (a priority badge, a title, the reasoning). Clean: go to **CI**.
4. For each finding: read the code and check it. Fix it if it's real. If it's wrong or not worth it, reject it with a one-line reason; don't change code just to make Codex stop. A finding that repeats one already rejected in the ledger, with no new argument, means you two disagree: stop and hand it to the user.
   If you rejected every finding (nothing to commit), Codex would only review the same commit again: reply in the threads (step 6), then stop the review rounds, go to **CI**, and hand the disagreement to the user at the end.
5. Run the repo's checks (its CLAUDE.md "Checks", tests, linters). Commit the fixes as one commit, `fix: address Codex review (round N)` (plus the repo's attribution lines), push.
6. Reply in each finding's thread: write `$work/reply-<id>.md` (`Fixed in <sha>: <what changed>` or `Not changed: <reason>`), then in a later command post it with the file's literal path (not through `$work`: the private-data hook can't check a file named through a shell variable):
   `gh api repos/<owner>/<repo>/pulls/<n>/comments/<id>/replies -F body=@<literal path>`.
   Add nothing private (the repo may be public: no secrets, personal data, local paths outside the repo).
7. Add the round to the ledger and go to the next round.

After round 5 with findings left, stop.

## CI

After a clean round, wait in the background for the PR's checks: `gh pr checks <n> --watch --fail-fast`. Right after a push it can report no checks before CI has started: retry for about a minute; still none: done. A failed check: read its log (`gh run view <run-id> --log-failed`), fix the cause, run the repo's checks, commit `fix: <what> (CI)` and push, then do one more review round (it counts toward the 5). A failure that isn't caused by the PR (an outage, a flaky runner): don't change code; tell the user.

## End

Tell the user, briefly: the PR link, rounds run, what was fixed, what was rejected and why, CI, and how it ended (clean, 5 rounds reached, a disagreement, Codex not set up, or an error). Then delete `$work`.
