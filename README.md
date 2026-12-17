# agentic-tools-public

Rules, skills and plugins for AI coding agents (Claude Code and compatible tools).

Contents are published gradually, one rule, skill or plugin at a time, so this
repository starts small and grows. Install instructions arrive with the first
installable content.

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
