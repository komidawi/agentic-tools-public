#!/usr/bin/env bash
# Install this repo's rules into ~/.claude/rules. Run with --help for the options.
# Installed files are listed in ~/.claude/rules/.agentic-tools-public.manifest.
# Only files in that list are ever replaced or deleted; any other rule is left alone.
# Runs on Bash 3.2 (macOS) and later: no associative arrays.

# Stop on errors, unset variables and failures inside pipes;
# an unmatched glob expands to nothing instead of itself.
set -euo pipefail
shopt -s nullglob

usage() {
  cat <<'EOF'
Usage: install.sh [--pull] [--adopt] [--dry-run] [--help]

Copy this repo's rules to ~/.claude/rules (or $CLAUDE_CONFIG_DIR/rules).

  --pull      update this checkout first (git pull --ff-only)
  --adopt     take over rule files that exist but were not installed by this script
  --dry-run   print what would change, and change nothing
  -h, --help  print this help
EOF
}

# Absolute path of this checkout: the parent of the advanced-install/ folder holding this script.
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Target rules folder; CLAUDE_CONFIG_DIR overrides ~/.claude when set.
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/rules"
# The list of files this script owns in $dest.
manifest="$dest/.agentic-tools-public.manifest"

# Read the flags.
pull=0; adopt=0; dry=0
for arg in "$@"; do
  case "$arg" in
    --pull) pull=1 ;;
    --adopt) adopt=1 ;;
    --dry-run) dry=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

# Without the repo's rules folder (script copied or moved elsewhere), the run below would delete
# every managed rule and install nothing: stop instead.
if [[ ! -d "$repo/rules" ]]; then
  echo "agentic-tools-public: no rules folder at $repo/rules; run this script from advanced-install/ in a clone" >&2
  exit 1
fi

# Print one line of the dry-run report.
would() { echo "agentic-tools-public: would $*"; }

# Optionally update the checkout. A failed pull (offline, diverged) is reported
# and the current checkout is installed anyway.
if [[ $pull -eq 1 ]]; then
  if [[ $dry -eq 1 ]]; then
    would "run git pull --ff-only (the lines below show the current checkout)"
  else
    git -C "$repo" pull --ff-only --quiet || echo "agentic-tools-public: pull failed, installing current checkout" >&2
  fi
fi

# Collect the files installed last time, one per line between newlines, so a name can be
# matched as *$'\n'name$'\n'*. The manifest may come from install.ps1 or an editor: accept CRLF
# and a missing final newline, and ignore any line that is not a plain file name, so a bad
# line cannot delete outside $dest.
managed=$'\n'
if [[ -f "$manifest" ]]; then
  while IFS= read -r name || [[ -n "$name" ]]; do
    name="${name%$'\r'}"
    [[ -z "$name" ]] && continue
    if [[ "$name" == */* || "$name" == *\\* || "$name" == . || "$name" == .. ]]; then
      echo "agentic-tools-public: ignored manifest line '$name' (not a plain file name)" >&2
      continue
    fi
    managed+="$name"$'\n'
  done < "$manifest"
fi
is_managed() { [[ "$managed" == *$'\n'"$1"$'\n'* ]]; }

if [[ $dry -eq 1 ]]; then
  # Report only: a managed file whose rule left the repo would be deleted.
  [[ -d "$dest" ]] || would "create $dest"
  while IFS= read -r name; do
    [[ -z "$name" || -f "$repo/rules/$name" ]] && continue
    would "remove $name (no longer in this repo)"
  done <<< "$managed"
else
  # Delete every file installed last time; the copy below puts back the ones still in the repo.
  # A rule removed from the repo is therefore removed from ~/.claude/rules too.
  mkdir -p "$dest"
  while IFS= read -r name; do
    [[ -n "$name" ]] && rm -f -- "$dest/$name"
  done <<< "$managed"
  # Build the fresh manifest next to the old one so the final mv is an atomic rename on the
  # same volume; the trap removes it if the script stops early.
  new_manifest=""
  trap 'rm -f -- "${new_manifest:-}"' EXIT
  new_manifest="$(mktemp "$manifest.XXXXXX")"
fi

# Copy each rule and record it in the new manifest.
for f in "$repo"/rules/*.md; do
  name="$(basename "$f")"
  # rules/README.md documents the rules for readers; it is not a rule.
  [[ "$name" == README.md ]] && continue
  target="$dest/$name"
  # A file with this name that we did not install belongs to someone else:
  # skip it unless --adopt was given.
  if [[ -e "$target" ]] && ! is_managed "$name" && [[ $adopt -eq 0 ]]; then
    echo "agentic-tools-public: skipped $name (exists and is not managed; use --adopt)" >&2
    continue
  fi
  if [[ $dry -eq 1 ]]; then
    if [[ ! -e "$target" ]]; then
      would "add $name"
    elif ! is_managed "$name"; then
      would "adopt $name (replaces the existing file)"
    elif ! cmp -s -- "$f" "$target"; then
      would "update $name"
    fi
    continue
  fi
  cp -- "$f" "$target"
  printf '%s\n' "$name" >> "$new_manifest"
done

if [[ $dry -eq 1 ]]; then
  echo "agentic-tools-public: dry run, nothing changed"
  exit 0
fi

# Replace the manifest in one step.
mv -- "$new_manifest" "$manifest"
