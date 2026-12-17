# Rules: before and after

## Table of Contents

- [commit-scope](#commit-scope)
- [execution-consent](#execution-consent)
- [response-format](#response-format)
- [saving-instructions](#saving-instructions)
- [severity-markers](#severity-markers)
- [shell-intent-comment](#shell-intent-comment)

## commit-scope

### What it does

- Stages only this task's files, by explicit path; never `git add -A`, `git add .` or `git commit -a`.
  Also for UI commit buttons.
- A file with uncommitted changes from before the session is never committed whole: the agent
  asks whether to commit both parts, only its own hunks (via `git apply --cached`), or skip it.
- Lists the files it left out, and asks when unsure.

### Why it helps

- No secrets, local config or debug leftovers in commits.
- Your unfinished work never lands under the agent's message.
- One task per commit: easy to review and revert.

### Example

> **You:** commit this

#### ❌Before

> ```
> git add -A
> git commit -m "Fix order timeout"
> ```
> Committed 4 files.

The commit also took `.env.local` and a `debug.log` that had nothing to do with the task.

#### ✅After

> ```
> git add src/OrderService.kt src/OrderServiceTest.kt
> git commit -m "Read order timeout from config"
> ```
> Committed 2 files. Left unstaged: `.env.local`, `debug.log` (not part of this task).

Only the files this session changed for the task are staged, by path; the rest is listed.

## execution-consent

### What it does

- Read-only until you consent with `!!`, `start` or `go`. "Fix X" is a request, not consent:
  the agent replies with a plan.
- Short answers:

  | You type | Meaning |
  | --- | --- |
  | `1a` | pick option a in question 1 (no consent) |
  | `ok` | pick the recommended ➡️ option |
  | `ok all`, `acc(ept) all` | ➡️ in every question |
  | `1a 2b kk` | your picks, ➡️ for the rest |
  | `1b !!` | picks plus consent |

- Read-only = reading and inspecting (`ls`, `grep`, `git diff`…), not scripts, tests or builds.
  Only a git-ignored `.claude/pre-consent-commands.local.md` can extend it; `AGENTS.md` cannot.
- Plans end with a numbered step list, with a 🔙 note when undoing is hard. Questions and the
  step list never share a message.
- Confirmed again even after `!!`: deleting files it didn't create, `rm -rf`, `git clean`,
  `git reset --hard`, force-push, installing software, non-local databases, secrets, permissions,
  creating issues.

### Why it helps

- You see every change before it happens, and how hard it is to undo.
- A round of decisions takes a few characters.
- A cloned repository can't grant itself commands.

### Example

> **You:** the order timeout is too short, fix it

#### ❌Before

> I raised the timeout to 30 s in `OrderService.kt`, ran the tests and pushed `fix/order-timeout`.

#### ✅After

> The timeout is hard-coded to 5 s at `OrderService.kt:42`.
>
> **After `!!` I will:**
> 1. Branch `fix/order-timeout` from `main`
> 2. `OrderService.kt`: read the timeout from config (default 30 s), test in `OrderServiceTest.kt`
> 3. `./gradlew test` and a local commit
> 4. Push to `origin` (🔙 undo needs a force-push)

Nothing changes until you answer `!!`; an answer like `2` alone would only be a selection.

## response-format

### What it does

- **Readability:** topics divided by `---`; each question under its own topic, never collected at the end.
- **Context line** at the end of every reply: tokens used and share of the compaction point,
  🟢 below 50%, 🟡 from 50%, 🔴 from 85%.
- **Tone:** no flattery, no apology ritual; a mistake gets one `Correction:` line.
- **Certainty:** nothing invented; claims that matter carry their source:

  | Marker | Source |
  | --- | --- |
  | 👀 | observed in this session |
  | 🌐 | fetched, with its URL |
  | 🧠 | memory, not checked |
  | ⤷ | inferred from what was observed |
  | 👤 | stated by you |
  | ❔ | not verified |

- **Push back:** real problems raised once, with reason and alternative; then you decide.
  No objections on taste; a claim that still holds isn't dropped under pressure.

### Why it helps

- You can tell a checked fact from a guess.
- You see compaction coming.
- The agent disagrees when the evidence says so.

### Example

> **You:** why does the build fail on CI but not locally?
>
> **Agent:** CI compiles with Java 17, which rejects the `--release 21` flag in `build.gradle.kts`.
>
> **You:** no, CI definitely uses 21

#### ❌Before

> You're absolutely right, my mistake! It must be something else then.

#### ✅After

> Still holds. 👀 The failing job's log prints `openjdk 17.0.9` at line 34. `ci.yml` asks for
> Java 21, but the job runs in `container: eclipse-temurin:17`, and that image's JDK compiles the build.
>
> 🟡 _240k (65%)_

The agent doesn't fold under pushback: it restates the claim with the evidence that supports it,
marks where that evidence comes from (👀 seen first-hand), and ends with the context-use line.

## saving-instructions

### What it does

- "Save / remember / always / never" goes to:
  - a **project** instruction file (`AGENTS.md` or the docs it points to), or
  - a **global** rule in `~/.claude/rules/`;
  - unclear scope → it asks first.
- Never edits an installer-managed rule (the next sync overwrites it); adds a new file or edits
  the source repository instead.
- Memory alone is never enough; a memory may point at the rule, not replace it.

### Why it helps

- Every session reads the instruction, not only those that recall a memory.
- Project instructions are versioned and shared with the team and other tools.
- Nothing vanishes on the next rule sync.

### Example

> **You:** always use pnpm in this repo, remember that

#### ❌Before

> Got it, saved to memory.

#### ✅After

> Added to `AGENTS.md` under "Tooling": use `pnpm`, never `npm` or `yarn`.

An explicit instruction goes into the project's instruction file (or `~/.claude/rules/` when it
applies everywhere), where every session reads it, not only into memory.

## severity-markers

### What it does

- One marker per flagged item in chat (findings, risks, notes), at the line start, highest that applies:

  | Marker | Severity | Meaning |
  | --- | --- | --- |
  | ⛔ | CRITICAL | blocks: data loss, security hole, broken build, wrong result |
  | ❗ | MAJOR | must be fixed before done, doesn't block |
  | ⚠️ | WARNING | likely problem worth acting on |
  | ℹ️ | INFO | neutral fact or context |
  | 💬 | COMMENT | opinion, suggestion, nit |

- Ordinary prose stays unmarked.
- Chat only: never in files, code comments, commits, PR or issue bodies.

### Why it helps

- Blockers and nits are told apart at a glance.
- One scale across every review.
- Files and history stay clean.

### Example

> **You:** review this diff

#### ❌Before

> - The SQL query is built by string concatenation.
> - `retryCount` is never reset.
> - Consider renaming `tmp` to something clearer.

#### ✅After

> - ⛔ The SQL query is built by string concatenation: injectable through `name`.
> - ⚠️ `retryCount` is never reset, so retries stop after the first failure.
> - 💬 `tmp` could be `pendingOrders`.

The marker shows at a glance what blocks the change and what is only a suggestion.

## shell-intent-comment

### What it does

- Every shell command (Bash, Zsh, PowerShell, cmd), read-only ones too, starts with a one-sentence
  comment on its purpose, not a paraphrase of the command.
- Destructive commands (`rm`, `git reset --hard`, force-push, DB drops, migrations, infrastructure)
  add `# risk: <what is irreversibly lost>`.
- One comment per pipeline or `&&` chain; `REM` instead of `#` in `cmd`.

### Why it helps

- You approve a command by its purpose, without decoding it.
- The risk is stated before it runs.
- Transcripts stay readable later.

### Example

> **You:** clean the build and rebuild

#### ❌Before

> ```
> rm -rf build
> ./gradlew build
> ```

#### ✅After

> ```
> # clearing stale build/ artifacts before a clean Gradle rebuild
> # risk: everything in build/ is deleted (regenerated by the build)
> rm -rf build
> ./gradlew build
> ```

Every command says what it is for, and a destructive one also says what it loses.
