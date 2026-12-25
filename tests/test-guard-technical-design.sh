#!/usr/bin/env bash

REPOSITORY="$(cd "$(dirname "$0")/.." && pwd)"
BUILT="${TECHNICAL_DESIGN_BUILT:-$REPOSITORY/distributions}"
GUARD="$BUILT/claude/hooks/guard-technical-design.sh"

pass=0
fail=0

verdict() {
  jq --null-input --arg file "$1" --arg content "$2" \
    '{tool_name:"Write",tool_input:{file_path:$file,content:$content}}' |
    bash "$GUARD"
}

check() {
  local label="$1" outcome="$2" detail="$3"
  if [ "$outcome" = "0" ]; then
    printf "  OK  %s\n" "$label"
    pass=$((pass + 1))
  else
    printf "  KO  %s — %s\n" "$label" "$detail"
    fail=$((fail + 1))
  fi
}

assert_refuses() {
  verdict "$2" "$3" | grep --quiet --fixed-strings '"deny"'
  check "$1" "$?" "the guard let it through"
}

assert_allows() {
  local answer
  answer="$(verdict "$2" "$3")"
  [ -z "$answer" ]
  check "$1" "$?" "the guard said $answer"
}

assert_names() {
  verdict "$2" "$3" | jq --raw-output '.hookSpecificOutput.permissionDecisionReason' |
    grep --quiet --fixed-strings -e "$4"
  check "$1" "$?" "the reason does not hold '$4'"
}

PAGE=/p/.technical-design/house-move.md

printf "Test group: how it is built is refused\n"
assert_refuses "a function name under Blockers" "$PAGE" '- **[Payment]** - saveInvoice has no retry. **Open:** the bank'
assert_refuses "a file path in the estimate" "$PAGE" '| US1 | src/move/boxes.ts lists the boxes | 3 |'
assert_refuses "a bare code file" "$PAGE" '- the list is kept in boxes.json'
assert_refuses "a call under the part's heading, in any file" /p/notes.md $'## Technical Design\nbook() is called'
assert_refuses "a table name under a design's Outcome, in any file" /p/notes.md $'## Technical Design\n- a list\n## Outcome\n- **Figure:** rows in box_list'
assert_refuses "a block of code" "$PAGE" $'```sql\nCREATE TABLE boxes\n```'
assert_refuses "a write with no file, under a part" "" $'## Question Log\n| use boxes.py? |'
assert_refuses "an edit's new text" .technical-design/a.md '- see lib/a.md'
assert_names "the refusal holds the line" "$PAGE" $'## Technical Design\n- saveInvoice has no retry' '- saveInvoice has no retry'
assert_names "the refusal names the format file" "$PAGE" '- the box_list is read' "technical-page.md"

printf "\nTest group: what the system will look like is allowed\n"
assert_allows "another page's own Outcome" /p/notes.md $'## Outcome\n- rows in box_list'
assert_allows "a mermaid diagram of what changes" "$PAGE" $'```mermaid\nflowchart LR\n  van_list --> bookVan\n```'
assert_allows "a strategy naming a kind of technology" "$PAGE" '| Strategy | 1. Use a message queue<br>2. Do nothing | 1 | [ADR](docs/adr/0001-queue.md) |'
assert_allows "a blocker with how it was removed" "$PAGE" '- **[Payment]** - the bank allows one retry. **Removed:** its published limits say so'
assert_allows "a technology's name and an address" "$PAGE" '- PostgreSQL holds it, as https://example.com/a_b/c.json says of Node.js'
assert_allows "another heading in a file outside .technical-design" /p/notes.md $'## Tech Steps\n- src/move/boxes.ts'
assert_allows "a file that is not a page" /p/.technical-design/a.sh 'boxList() { :; }'

printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]
