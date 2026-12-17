#!/usr/bin/env bash
# Install this repo's rules into ~/.claude/rules.
# Usage: install.sh [--pull] [--adopt]
#   --pull   update this checkout first (git pull --ff-only)
#   --adopt  take over rule files that already exist but were not installed by this script
# Installed files are listed in ~/.claude/rules/.agentic-tools-public.manifest.
# Only files in that list are ever replaced or deleted; any other rule is left alone.

# Stop on errors, unset variables and failures inside pipes;
# an unmatched glob expands to nothing instead of itself.
set -euo pipefail
shopt -s nullglob

# Absolute path of this checkout (the folder holding this script).
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Target rules folder; CLAUDE_CONFIG_DIR overrides ~/.claude when set.
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/rules"
# The list of files this script owns in $dest.
manifest="$dest/.agentic-tools-public.manifest"

# Read the flags.
pull=0; adopt=0
for arg in "$@"; do
  case "$arg" in
    --pull) pull=1 ;;
    --adopt) adopt=1 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

# Optionally update the checkout. A failed pull (offline, diverged) is reported
# and the current checkout is installed anyway.
if [[ $pull -eq 1 ]]; then
  git -C "$repo" pull --ff-only --quiet || echo "agentic-tools-public: pull failed, installing current checkout" >&2
fi

# Make sure the target folder and the manifest exist.
mkdir -p "$dest"
touch "$manifest"

# Delete every file installed last time; the copy below puts back the ones still in the repo.
# A rule removed from the repo is therefore removed from ~/.claude/rules too.
# The manifest may come from install.ps1 or an editor: accept CRLF and a missing final newline,
# and ignore any line that is not a plain file name, so a bad line cannot delete outside $dest.
while IFS= read -r name || [[ -n "$name" ]]; do
  name="${name%$'\r'}"
  [[ -z "$name" ]] && continue
  if [[ "$name" == */* || "$name" == *\\* || "$name" == . || "$name" == .. ]]; then
    echo "agentic-tools-public: ignored manifest line '$name' (not a plain file name)" >&2
    continue
  fi
  rm -f -- "$dest/$name"
done < "$manifest"

# Copy each rule and record it in a fresh manifest, built next to the old one so the final
# mv is an atomic rename on the same volume; the trap removes it if the script stops early.
new_manifest=""
trap 'rm -f -- "${new_manifest:-}"' EXIT
new_manifest="$(mktemp "$manifest.XXXXXX")"
for f in "$repo"/rules/*.md; do
  name="$(basename "$f")"
  # rules/README.md documents the rules for readers; it is not a rule.
  [[ "$name" == README.md ]] && continue
  # A file with this name that we did not install belongs to someone else:
  # skip it unless --adopt was given.
  if [[ -e "$dest/$name" && $adopt -eq 0 ]]; then
    echo "agentic-tools-public: skipped $name (exists and is not managed; use --adopt)" >&2
    continue
  fi
  cp -- "$f" "$dest/$name"
  printf '%s\n' "$name" >> "$new_manifest"
done

# Replace the manifest in one step.
mv -- "$new_manifest" "$manifest"
