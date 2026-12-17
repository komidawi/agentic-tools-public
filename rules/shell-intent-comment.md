## Shell commands — intent comment

Before every shell invocation (Bash, Zsh, PowerShell, cmd), prefix the command with a comment line:

    # <what I'm trying to achieve and what this command will do>
    <the actual command>

Rules:
- One sentence, concrete (what changes / what I'm reading), not a paraphrase of the command.
  Bad:  `# why: running rm -rf build`
  Good: `# clearing stale build/ artifacts before a clean Gradle rebuild`
- Applies to EVERY shell command, read-only ones included (ls, grep, git status) — consistency
  matters more than brevity.
- For destructive commands (rm, git reset --hard, force push, DB drops, migrations,
  infra/Terraform changes) add a second line: `# risk: <what is irreversibly lost>`.
- The comment does not replace the tool's `description` field — fill in both.
- Pipelines and `&&` chains: a single comment for the whole block, describing the end effect.
- Heredocs / multi-line scripts: comment goes at the very top, before the first line.
- Use the shell's own comment syntax: `#` in Bash, Zsh and PowerShell; `REM` in Windows `cmd`.
