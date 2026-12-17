## Saving what the user tells you to remember

When the user explicitly says to save, remember, or "always/never" do something:

- Decide the scope first:
  - **Project** — applies to one repository or project: write it into that project's instruction files
    (`AGENTS.md`, or the project's workflow/rules docs it points to).
  - **Global** — applies across projects: write it into a file in `~/.claude/rules/`.
- If the scope is unclear, ask before writing.
- Never edit a rule file that an installer copied in: its next sync overwrites the edit. Create a new
  file, or edit the installer's source repository.
- Memory alone is never enough for an explicit instruction. Memory is for things noticed without being told
  (context, preferences inferred from work). A memory may point at the rule, never replace it.
