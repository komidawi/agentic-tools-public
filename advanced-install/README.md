# Advanced install: the rules installer script

Most people do not need this. The default install in the [main README](../README.md#install) is
to ask your agent to copy or adapt what you want. Use the script when you want the rules kept
in sync with this repository automatically, and accept the tradeoffs below.

## Usage

Clone the repository, then run the installer from the clone:

```
./advanced-install/install.sh          # Linux, macOS, Git Bash
./advanced-install/install.ps1         # Windows PowerShell 5.1 or PowerShell 7
```

Rules from `rules/` are copied to `~/.claude/rules/` (or `$CLAUDE_CONFIG_DIR/rules/` when that
is set). The copied files are listed in `~/.claude/rules/.agentic-tools-public.manifest`, and
the installer only ever replaces or deletes files in that list. A rule removed from the
repository is removed from `~/.claude/rules/` on the next run.

- An existing rule with the same name is skipped with a warning. Pass `--adopt` (`-Adopt`)
  to let the installer take it over.
- `--pull` (`-Pull`) runs `git pull --ff-only` first. Running
  `advanced-install/install.sh --pull` from a Claude Code `SessionStart` hook keeps the rules
  up to date.
- `--dry-run` (`-WhatIf`) prints what would change and changes nothing.
- `./advanced-install/install.sh --help` (`Get-Help ./advanced-install/install.ps1 -Detailed`)
  lists every option.

## Why it is more complicated

Claude Code plugins cannot ship rules, so rules need their own installer. To be safe next to
rules you wrote yourself, it has to track which files it owns (the manifest), refuse to
overwrite files it does not own, and delete only what it installed. It also has to behave the
same in two languages, Bash 3.2+ and PowerShell 5.1+, on Linux, macOS and Windows.

## Tradeoffs

What you get:

- Automatic updates: with `--pull` in a `SessionStart` hook, every session starts with the
  current rules.
- Clean removal: a rule deleted upstream disappears locally too.

What it costs:

- The clone has to stay at a fixed path, and the hook has to point at it.
- `--pull` from a hook installs whatever is upstream at every session start. You trust each
  future commit without reviewing it first.
- It only copies. Your edits to an installed rule are overwritten on the next run, and there
  is no per-project or per-person adaptation. Put your changes in a separate rule file instead.
- Name clashes are skipped unless you pass `--adopt`, and the manifest decides what may be
  deleted. Editing or losing the manifest changes what the installer treats as its own.

If you prefer to review changes and adapt rules to your own conventions, use the default
agent-driven install instead, and repeat it when you want updates.
