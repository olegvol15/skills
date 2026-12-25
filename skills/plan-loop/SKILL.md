---
name: plan-loop
description: Get an implementation plan reviewed by Codex and agy (Antigravity's CLI), each open in another pane of this tmux session; take their findings into the plan and send it back until both find nothing (at most 5 rounds), then ask the user to approve it. Use when the user runs /plan-loop, asks to have a plan reviewed by Codex and agy, or before asking approval for a plan (global CLAUDE.md).
compatibility: Claude Code in tmux, with the Codex CLI (and agy for plan-loop); gh signed in to GitHub
metadata:
  agents: "claude"
  surface: "agent"
---

# Plan loop: Codex and agy review the plan, Claude revises it, until clean

The plan is the file plan mode writes (or the one the user names). Nothing is implemented during the loop; the user approves the plan at the end.

The reviewers are the Codex and agy the user has open in other panes of this tmux session. You type each request into their panes; each writes its answer to a file. Their sandboxes block tmux, so they can't type back.

## Start

1. Inside tmux. Find the panes: `tmux list-panes -s -F '#{pane_id} #{pane_current_command} #{pane_current_path}'`, rows with `codex` and `agy`, not `$TMUX_PANE`. Each pane's path must be the repo the plan is about (or inside it). Neither found: stop and ask the user to start them. Only one: say so and go on with that one. Several of one kind: ask which. Tell the user not to type into those panes while the loop runs.
2. Make a work folder `$work`: a new folder in the session's scratchpad (else `mktemp -d`). Both reviewers can write there.
3. Keep `$work/ledger.md`: one line per finding so far, `round N · <reviewer> · [Px] title · taken in: <how>` or `· rejected: <reason>`.

## The request (`$work/request-<reviewer>-N.md`)

Round 1:

```
Review this implementation plan for the <repo> repo (you are in it):
<absolute path of the plan file>

<two or three lines: what the plan changes, and the files to read
alongside it>. Read the plan and the current code it changes.

Report only actionable problems with the plan: things that would break,
security or safety holes, migration gaps, missing pieces, or a clearly
simpler design. Each as:
- [P0|P1|P2|P3] short title — plan section (or path:line)
  why it is a problem, and the concrete failure.
Earlier rounds: none.
End with exactly one line: VERDICT: CLEAN or VERDICT: ISSUES

Don't change any files. When done, write your whole answer to
$work/reply-<reviewer>-N.tmp, then mv it to $work/reply-<reviewer>-N.md.
```

From round 2, start with `I revised the plan after round N-1 (yours and the other reviewer's): <path>`, ask for a review of the revised plan against the current code, name the changes to check in particular, and replace `Earlier rounds: none.` with the ledger and `(don't raise these again unless the revision or the reason given is wrong; then say exactly why)`. The mv makes the file appear only when complete.

## Each round (N = 1..5)

1. Snapshot the repo after your own plan edits: `{ git status --porcelain; git diff HEAD; git ls-files -oz --exclude-standard | xargs -0 shasum; } | shasum` (staged, unstaged and untracked contents). Send the request to every reviewer, also one that was clean last round: each must approve the same revision. Send one line, wait a second, then Enter (a newline in the text would submit early, and an Enter right after the text is taken as part of a paste and ignored):

   ```sh
   tmux send-keys -t <pane> -l "Round N: review the plan as described in $work/request-<reviewer>-N.md (read it and follow it exactly)."
   sleep 1; tmux send-keys -t <pane> Enter
   ```

   From round 2 start the line with `I revised the plan.` Spell out the pane ids and paths per reviewer (zsh doesn't split `$p` into words, so `set -- $p` loops break). If a pane is still busy from an earlier request (Codex shows `esc to interrupt`), wait for it first. Check it started within ~10 s (the pane shows it working); if not, send Enter once more; still not: stop and show the user the pane.
2. Wait **in the background** for each reply (a review takes minutes), one wait per reviewer: `end=$(( $(date +%s) + 1200 )); until [ -f "$work/reply-<reviewer>-N.md" ] || [ "$(date +%s)" -ge $end ]; do sleep 5; done` (wall-clock time: counting sleeps would stretch past 20 minutes while the Mac sleeps). No reply after 20 minutes: stop and show the user the end of that pane (it may wait for an approval or ask something). After the replies, the snapshot must be unchanged; if a reviewer changed files, stop and tell the user.
3. Read the replies. An empty reply, or one that says the reviewer couldn't finish, is not clean: stop and show it to the user. A reviewer is clean when its reply has no `[Px]` findings and ends with `VERDICT: CLEAN`. All clean on this revision: go to **End**. A clean reviewer still reviews the next revision.
4. For each finding: check it against the code. Take it into the plan if it's real; merge findings the two reviewers share. If it's wrong or not worth it, reject it with a one-line reason; don't change the plan just to make a reviewer stop. A finding that repeats one already rejected in the ledger, with no new argument, means you disagree: stop and hand it to the user. Prefer a simpler design over stacking mitigations when findings pile up in one area.
5. Revise the plan file. Keep one line per round in its Context section: `Round N: Codex (k) and agy (m, j overlapping): taken in: <short list>; rejected: <list and why>`, so the user sees the history and the next round's reviewers know what changed.
6. Add the round to the ledger and go to the next round.

After round 5 with findings left: take in the ones you agree with, note them in the Context line ("without a further round"), and go to **End**.

## End

Tell each reviewer's pane `Loop finished, thanks.` (same send-keys, sleep, Enter), then delete `$work`. Tell the user, briefly: rounds run, the main changes the reviews made, what was rejected and why, and how it ended (both clean, 5 rounds reached, a disagreement, or an error). Then ask the user to approve the plan (in plan mode, with ExitPlanMode). Don't implement before that.
