## Commit scope — relevant files only

When asked to commit, in words or through a UI action such as the Claude desktop app's commit button:
- Stage only files this session changed for the current task, by explicit path (`git add <file>`), never `git add -A` / `git add .` / `git commit -a`.
- A file that already had uncommitted changes before this session (see the session-start git status) is never staged whole without asking: show which hunks predate the session and ask whether to commit both, only this session's hunks, or skip the file. To stage only some hunks, use `git diff <file>` → keep the wanted hunks → `git apply --cached` (`git add -p` is interactive).
- Leave unrelated modified or untracked files unstaged, and list them in the reply.
- If it's unclear whether a file belongs, ask before staging it.
