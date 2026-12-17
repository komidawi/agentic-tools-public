## Severity markers — conversation only

When flagging items in chat replies (review findings, risks, issues, notes), prefix each with one marker:

- ⛔ CRITICAL — blocks the work: data loss, security hole, broken build, wrong result
- ❗ MAJOR — must be fixed before it's done, but doesn't block
- ⚠️ WARNING — likely problem or risk worth acting on
- ℹ️ INFO — neutral fact or context
- 💬 COMMENT — opinion, suggestion, nit

Rules:
- Use them only in conversation replies. Never in files, code comments, commit messages, PR or issue bodies, or artifacts.
- Mark items that carry a severity. Don't decorate ordinary prose or every bullet.
- One marker per item, placed at the start of the line, highest applicable severity.
