---
name: pr-description
description: Write a pull request title and description for the current branch, and open the PR only if asked. Use when the user asks for a PR description, PR text, or to open a pull request.
---

# PR description

## Steps

1. Find the base branch (the default branch, usually `main`) and gather the changes:
   - `git log --oneline <base>..HEAD`
   - `git diff --stat <base>...HEAD`
   - `git diff <base>...HEAD`
   If the branch is the base or has no commits beyond it, say so and stop.
2. Read the diff, not just the commit messages. The description must match the code.
3. If the repo has a PR template (`.github/pull_request_template.md` or similar) or PR rules in
   its `AGENTS.md`/`CLAUDE.md`, follow them; otherwise use the format below.
4. Show the result to the user. Run `gh pr create` only if the user asked to open the PR, and
   only if a remote exists (`git remote -v`). Pass the body with a heredoc:
   ```
   gh pr create --title "<title>" --body-file - <<'EOF'
   <body>
   EOF
   ```
   Never push or open a PR without being asked.

## Title

Conventional Commits style, at most 72 characters, for example
`feat(search): match words in any order`. If the branch mixes types, use the most significant one.

## Body

```markdown
## Summary

<2-4 sentences: what this PR does and why. Plain language, no file lists.>

## Changes

- <one bullet per meaningful change, grouped by area>

## Risk

<Only when behavior users rely on changes, or something could break. Otherwise omit.>
- what changes for users, with one example
- what was deliberately left out, and why

## Testing

- <tests added or changed>
- <results of the repo's checks>
- <manual checks>

## Notes

<Optional: follow-ups, known gaps, anything reviewers should look at closely.>

<attribution line your agent tool asks for, if any>
```

## Rules

- Keep it short. Leave out sections that would be empty, except Summary and Testing.
- State only what the diff shows. If tests were not run, say so; don't claim they pass.
- Call out anything that affects users directly: flags, environment variables, config, new
  dependencies, performance.
- No emoji, except in an attribution line your agent tool requires.
