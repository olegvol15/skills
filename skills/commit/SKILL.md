---
name: commit
description: Create a git commit in the Conventional Commits format, following the repo's own commit rules. Use when the user asks to commit, make a commit, or write a commit message.
---

# Commit

Commit only when the user asked for it. Never push.

## Steps

1. Run `git status --short`, `git diff` and `git diff --staged` to see what changed.
2. Find the repo's commit rules: a "Commits" section in `AGENTS.md`, `CLAUDE.md`,
   `CONTRIBUTING.md`, or a commitlint config. They win over the defaults below (types, scopes,
   trailers). Without any, follow the style of `git log --oneline -20`.
3. Decide what belongs in this commit:
   - If the user named files or a scope, commit only that.
   - If the changes cover unrelated things, propose splitting them into separate commits and ask
     before committing.
   - Never stage secrets, `.env` files, build output or editor files.
4. Run the repo's checks (from its `AGENTS.md`/`CLAUDE.md`) when code is part of the commit. If
   they fail, report the failures and ask whether to commit anyway.
5. Stage the files by name (`git add <paths>`). Avoid `git add -A` unless every change belongs.
6. Write the message (format below) and commit with a heredoc so line breaks survive:
   ```
   git commit -F - <<'EOF'
   <message>
   EOF
   ```
7. Show `git log --oneline -1` and `git status --short`, and mention anything left uncommitted.

## Message format

```
<type>(<scope>): <summary>

<body>

<footer>
```

**Type**, unless the repo lists its own:
- `feat`: a new user-visible capability
- `fix`: a bug fix
- `refactor`: a code change with no behavior change
- `perf`: faster or lighter with no behavior change
- `test`: tests only
- `docs`: documentation only
- `build`: build system, dependencies, packaging
- `ci`: CI configuration
- `chore`: everything else (tooling, cleanup)

**Scope** (optional, one word): the area the change touches, from the repo's list if it has one.
Leave it out if the change spans several areas.

**Summary:**
- imperative mood ("add", not "added" or "adds"), lowercase first word, no trailing period
- at most 72 characters for the whole first line
- says what changes for users of the project, not which files were edited

**Body** (skip it for trivial changes): wrap at 72 columns. Explain why the change is needed and
anything a reviewer would not see in the diff.

**Footer:**
- `BREAKING CHANGE: <what breaks>` for incompatible changes, plus `!` after the type:
  `feat(cli)!: ...`.
- End with the co-author trailer your agent tool asks for, if it gives one. Never invent one.

## Example

```
fix(parser): keep quoted words together

A quoted word with a space was split in two, so the suggestion
dropped the quotes and changed the command's meaning.
```
