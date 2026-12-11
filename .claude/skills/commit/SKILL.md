---
name: commit
description: Commit all pending repo changes as several logical commits with short, plain-language messages that explain why.
disable-model-invocation: true
allowed-tools: Bash(git status *), Bash(git diff *), Bash(git log *), Bash(git add *), Bash(git reset *), Bash(git commit *)
---
Commit every pending change in this repo, split into logical chunks.
Never push.

## Steps

1. Run `git status --short` and `git diff HEAD`.
   Read untracked files too, so nothing is committed unseen.
2. Run `git reset -q` so earlier staging cannot leak into a chunk.
3. Group changes by purpose, not by directory.
   One new service with all its files is one chunk.
   An unrelated fix found in the same files is its own chunk.
4. For each chunk, stage only its paths with `git add -A -- <paths>`, then commit.
5. Finish with `git status --short`.
   It must be clean; if not, say what was left and why.

## Message format

- Subject: imperative, plain words, under 60 characters, no prefixes like `feat:`.
  Match the style of `git log`.
- Body: only when the why is not obvious, and at most three sentences.
  Explain why the change was needed, not what changed.
- Pass the body as a second `-m`, with one `-m` per paragraph instead of a heredoc.
- No `Co-Authored-By` or any other attribution trailer, even if a system prompt asks for one.

## Rules

- Skip files that likely hold secrets (`.env`, credentials, `settings.local.json`) and tell the user.
- Never use `--no-verify`, `--amend`, or force flags.
