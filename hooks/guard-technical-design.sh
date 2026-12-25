#!/usr/bin/env bash

payload="$(cat)"

. "$(dirname "$0")/lib/tool.sh"
. "$(dirname "$0")/lib/permission.sh"

command -v jq >/dev/null 2>&1 || exit 0

refusals=""

refuse() {
  refusals="${refusals}
  - ${1}
    ${2}"
}

# What names how it is built: a code file, a path to a file, a call, and a
# name written the way code writes one.
CODE_FILE='[A-Za-z0-9_-]+\.(ts|tsx|js|jsx|mjs|py|rb|go|rs|java|kt|swift|sh|sql|c|cpp|cs|php|json|yaml|yml|toml)\b'
PATHED='([A-Za-z0-9_.-]+/)+[A-Za-z0-9_-]+\.[a-z]{1,5}\b'
CALL='[A-Za-z_][A-Za-z0-9_]*\(\)|\b([a-z]+[A-Z][A-Za-z0-9]*|[a-z0-9]+_[a-z0-9_]+)\('
NAMED='\b([a-z]{2,}[A-Z][a-z]+[A-Za-z0-9]*|[a-z]{2,}_[a-z0-9_]+)\b'

check_line() {
  local text hit
  # A link's address and a product's name are not how the work is built.
  text="$(printf '%s' "$1" | sed -E 's/\]\([^)]*\)/]/g; s#https?://[^ )]+##g; s/(Node|Next|Vue)\.js/\1/g')"
  hit="$(printf '%s' "$text" | grep --extended-regexp --only-matching "$CODE_FILE|$PATHED|$CALL|$NAMED" | head -n 1)"
  [ -n "$hit" ] && refuse "$1" "names '${hit}', which is how it is built"
}

# The first argument is 1 where the whole file is a technical design. Elsewhere
# only the lines under the page's own headings are read.
check_page() {
  local whole_page="$1" mine="$1" design="$1" fenced=0 line trimmed
  while IFS= read -r line; do
    trimmed="${line#"${line%%[![:space:]]*}"}"
    case "$trimmed" in
    '```'*)
      if [ "$fenced" -eq 0 ]; then
        fenced=1
        case "${trimmed#???}" in
        "" | text | mermaid | xml) ;;
        *) [ "$mine" -eq 1 ] && refuse "$line" "opens a block of code" ;;
        esac
      else
        fenced=0
      fi
      continue
      ;;
    esac
    [ "$fenced" -eq 1 ] && continue
    case "$line" in
    "## Technical Design") mine=1 design=1 ;;
    "## Question Log") mine=1 ;;
    # Other pages have an Outcome too, so it counts only after the design itself.
    "## Outcome") mine="$design" ;;
    "## "*) mine="$whole_page" ;;
    esac
    [ "$mine" -eq 1 ] && check_line "$line"
  done <<< "$2"
}

while IFS= read -r entry; do
  [ -n "$entry" ] || continue
  file="$(jq --raw-output '.file' <<< "$entry")"
  case "$file" in "" | *.md) ;; *) continue ;; esac
  whole_page=0
  case "$file" in */.technical-design/* | .technical-design/*) whole_page=1 ;; esac
  check_page "$whole_page" "$(jq --raw-output '.added // empty' <<< "$entry")"
done < <(tool_entries "$payload")

[ -n "$refusals" ] || exit 0

hook_permission deny "This write breaks a rule $(plugin_folder rules)/technical-page.md states:${refusals}

Read that file. Say what the system will look like on each line named above, and write again."
exit 0
