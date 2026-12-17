#!/usr/bin/env bash
# Check that the READMEs cover exactly the rules in rules/ (rules/README.md itself is not a rule):
#   README.md        a row starting with "| `<name>` |" in its "## Rules" section per rule
#   rules/README.md  a "## <name>" section (before-and-after example) per rule
# Each check also fails on an entry whose rules/<name>.md does not exist.
# Usage: scripts/check-readme.sh [--staged]
#   --staged  check the index of the calling worktree (for a pre-commit hook)
#   default   check the working tree of this script's own repo
# Exit code: 0 in sync, 1 out of sync, 2 usage error.

# Stop on errors, unset variables and failures inside pipes.
set -euo pipefail

# mapfile and associative arrays need Bash 4 (macOS ships 3.2: install a newer bash).
if ((BASH_VERSINFO[0] < 4)); then
  echo "check-readme: needs Bash 4 or later, this is $BASH_VERSION" >&2
  exit 2
fi

# The committing worktree for --staged, else the repo this script lives in.
case "${1:-}" in
  --staged) staged=1; repo="$(git rev-parse --show-toplevel)" ;;
  "") staged=0; repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" ;;
  *) echo "usage: $0 [--staged]" >&2; exit 2 ;;
esac
cd "$repo"

# Rule names from the files: the index for --staged, else tracked and untracked non-ignored files.
# Captured in a plain assignment first, so set -e stops on a git error instead of the error
# vanishing inside a process substitution and every rule looking deleted.
if ((staged)); then
  list="$(git ls-files --cached -- 'rules/*.md')"
else
  list="$(git ls-files --cached --others --exclude-standard -- 'rules/*.md')"
fi
# An empty list must give no entries, not one empty name.
paths=()
[[ -z "$list" ]] || mapfile -t paths <<< "$list"
declare -A is_rule=()
rules=()
for p in "${paths[@]}"; do
  # Only direct children of rules/, minus the folder's own README; drop folder and suffix.
  [[ "$p" == rules/*/* || "$p" == rules/README.md ]] && continue
  name="${p#rules/}"
  rules+=("${name%.md}")
  is_rule[${name%.md}]=1
done

# Print a file's text: the staged copy for --staged, else the file on disk; empty when missing.
read_doc() {
  if ((staged)); then
    git show ":$1" 2>/dev/null || true
  else
    cat -- "$1" 2>/dev/null || true
  fi
}

fail=0
# Compare one document's rule names (on stdin, one per line) with the rule files.
# $1 = document path, $2 = what each rule needs there (for the message).
compare() {
  local doc="$1" what="$2" name
  local -A listed=()
  while IFS= read -r name; do
    [[ -n "$name" ]] && listed[$name]=1
  done
  for name in "${rules[@]}"; do
    if [[ -z "${listed[$name]:-}" ]]; then
      echo "check-readme: rules/$name.md has no $what in $doc" >&2
      fail=1
    fi
  done
  for name in "${!listed[@]}"; do
    if [[ -z "${is_rule[$name]:-}" ]]; then
      echo "check-readme: $doc has a $what for \`$name\`, but rules/$name.md does not exist" >&2
      fail=1
    fi
  done
}

# README.md: "| `name` |" rows between "## Rules" and the next "## " heading.
compare README.md "row in the ## Rules table" < <(
  read_doc README.md | awk '/^## /{inside=($0 ~ /^## Rules[[:space:]]*$/); next}
    inside && match($0, /^\| `[^`]+` \|/) {print substr($0, 4, RLENGTH - 6)}'
)

# rules/README.md: "## name" headings; one word only, so "## Table of Contents" is not a rule.
compare rules/README.md "## section" < <(
  read_doc rules/README.md | sed -n 's/^## \([^[:space:]]*\)[[:space:]]*$/\1/p'
)

exit $fail
