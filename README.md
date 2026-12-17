# agentic-tools-public

Rules, skills and plugins for AI coding agents (Claude Code and compatible tools).

Contents are published gradually, one rule, skill or plugin at a time, so this
repository starts small and grows. Install instructions arrive with the first
installable content.

## Rules

Rules are Markdown files for `~/.claude/rules/`, loaded into every session.
[rules/README.md](rules/README.md) shows each one in a before-and-after example.

| Rule | What it does |
| --- | --- |
| `commit-scope` | Commits only the files this session changed for the task, staged by path. Asks before committing a file that already had uncommitted changes. |
| `execution-consent` | Keeps the agent read-only until you consent with `!!`. You answer questions with short tokens (`1a`, `ok all`, `kk`). Every planned action ends with a numbered step list, and destructive actions are confirmed again. |
| `response-format` | Separates topics, keeps each decision under its topic and ends replies with a context-usage line. Bans flattery and apology rituals, marks where each claim comes from (observed, fetched, memory, inferred), and pushes back once on real problems. |
| `saving-instructions` | Writes "remember / always / never" requests into project instruction files or `~/.claude/rules/`, never into memory alone. Never edits rules an installer manages. |
| `severity-markers` | Prefixes findings in chat with ⛔ ❗ ⚠️ ℹ️ 💬, and never uses them in files, code or commits. |
| `shell-intent-comment` | Puts a one-line intent comment before every shell command, plus a `# risk:` line before destructive ones. |

## Recommended settings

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

## License

[MIT](LICENSE). Folders that carry their own `LICENSE` or `NOTICE` (for example, forks
of other authors' work) are covered by those files.
