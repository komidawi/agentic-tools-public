# agentic-tools-public

Rules, skills and plugins for AI coding agents (Claude Code and compatible tools).

Contents are published gradually, one rule, skill or plugin at a time, so this
repository starts small and grows.

## Rules

Rules are Markdown files for `~/.claude/rules/`, loaded into every session.
[rules/README.md](rules/README.md) shows each one in a before-and-after example.

| Rule | What it does |
| --- | --- |
| `commit-scope` | Commits only this task's files, staged by path. |
| `execution-consent` | Stays read-only until you consent with `!!`; every plan ends with a step list. |
| `response-format` | Keeps topics apart, marks where each claim comes from, and ends with a context-usage line. |
| `saving-instructions` | Saves "remember / always / never" to instruction files, not memory alone. |
| `severity-markers` | Marks findings in chat by severity: ⛔ ❗ ⚠️ ℹ️ 💬. |
| `shell-intent-comment` | Puts an intent comment before every shell command, plus a `# risk:` line before destructive ones. |

### Install

Clone the repository, then run the installer from it:

```
./install.sh          # Linux, macOS, Git Bash
./install.ps1         # Windows PowerShell 5.1 or PowerShell 7
```

Rules are copied to `~/.claude/rules/` (or `$CLAUDE_CONFIG_DIR/rules/` when that is set).
The copied files are listed in `~/.claude/rules/.agentic-tools-public.manifest`, and the
installer only ever replaces or deletes files in that list, so your own rules are safe. A rule
removed from the repository is removed from `~/.claude/rules/` on the next run.

- An existing rule with the same name is skipped with a warning. Pass `--adopt` (`-Adopt`)
  to let the installer take it over.
- `--pull` (`-Pull`) runs `git pull --ff-only` first. Running `./install.sh --pull` from a
  Claude Code `SessionStart` hook keeps the rules up to date.
- `--dry-run` (`-WhatIf`) prints what would change and changes nothing.
- `./install.sh --help` (`Get-Help ./install.ps1 -Detailed`) lists every option.

## Recommended setup

### Settings

The `execution-consent` rule expects questions as plain chat text, answered with short tokens
(`1a`, `kk`, `ok all !!`). Claude Code's question tool shows pop-up choices instead, which those
tokens cannot answer, so deny it in `~/.claude/settings.json`:

```json
{
  "permissions": {
    "deny": ["AskUserQuestion"]
  }
}
```

### Context7

[Context7](https://github.com/upstash/context7) (by Upstash, not part of this repo) is an MCP
server that gives the agent current, version-specific library docs, so it stops guessing APIs
from training data. Install it from upstream:

```
npx ctx7 setup --claude
```

That sets up:

- the `context7` MCP server (in `~/.claude.json`)
- the rule `~/.claude/rules/context7.md`
  ([upstream source](https://github.com/upstash/context7/blob/master/rules/context7-mcp.md)):
  look up docs through Context7 before answering about or writing code with a library,
  framework, SDK, API, CLI or cloud service, even a well-known one; skip it for refactoring and
  general concepts
- the `context7-mcp` skill

This repo's installer does not manage that rule. The `response-format` rule's 🌐 marker covers
Context7 lookups.

## License

[MIT](LICENSE). Folders that carry their own `LICENSE` or `NOTICE` (for example, forks
of other authors' work) are covered by those files.
