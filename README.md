# agentic-tools-public

Rules, skills and plugins for AI coding agents (Claude Code and compatible tools).

Contents are published gradually, one rule, skill or plugin at a time, so this
repository starts small and grows.

## Install

Ask your coding agent to do it. Paste this prompt:

```
Read https://github.com/komidawi/agentic-tools-public/blob/main/INSTALL.md and follow it:
ask me what I need from this repository, then copy or adapt it for me.
```

The agent asks which rules you want, where they go, and whether to adapt them to your
conventions, then does the copying. To pick up updates, ask again later.

To keep the rules in sync automatically with a script instead, see
[advanced-install/README.md](advanced-install/README.md). It needs a local clone and a
`SessionStart` hook, and it installs upstream changes without review.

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

This repo's install does not manage that rule. The `response-format` rule's 🌐 marker covers
Context7 lookups.

## License

[MIT](LICENSE). Folders that carry their own `LICENSE` or `NOTICE` (for example, forks
of other authors' work) are covered by those files.
