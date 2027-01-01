#!/usr/bin/env bash

REPOSITORY="$(cd "$(dirname "$0")/.." && pwd)"
BUILT="${TECHNICAL_DESIGN_BUILT:-$REPOSITORY/distributions}"
LOADER="$BUILT/claude/hooks/load-rules.sh"
RULES="$BUILT/claude/rules"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

pass=0
fail=0

assert() {
  local label="$1" outcome="$2" detail="$3"
  if [ "$outcome" = "0" ]; then
    printf "  OK  %s\n" "$label"
    pass=$((pass + 1))
  else
    printf "  KO  %s — %s\n" "$label" "$detail"
    fail=$((fail + 1))
  fi
}

payload="$(jq --null-input --compact-output \
  '{hook_event_name:"SessionStart",session_id:"test-load",source:"startup"}')"
printed="$(printf '%s' "$payload" | bash "$LOADER" 2>/dev/null)"

printf "Test group: the pointer reaches the session\n"

printf '%s' "$printed" | grep --quiet --fixed-strings "Technical design"
assert "the loader prints the heading" "$?" "no such heading on stdout"

printf '%s' "$printed" | grep --quiet --fixed-strings "$RULES/technical-page.md"
assert "the pointer carries an absolute path" "$?" \
  "it printed '$(printf '%s' "$printed" | grep 'technical-page.md')', and an installed copy is unpacked elsewhere"

printf '%s' "$printed" | grep --quiet --extended-regexp '(^| )rules/technical-page\.md'
[ "$?" = "1" ]
assert "and no relative one is left beside it" "$?" "a relative path reached the session too"

printf '%s' "$printed" | grep --quiet --fixed-strings '{technical-page}'
[ "$?" = "1" ]
assert "the placeholder is filled in" "$?" "the placeholder reached the session unfilled"

printf "\nTest group: one table holds the stories and the work\n"

grep --quiet --extended-regexp '^\| Story +\| What it delivers +\| Points +\|' "$RULES/technical-page.md"
assert "the estimate's table names the story, what it delivers and the points" "$?" "no such header"

grep --quiet --fixed-strings "One row for each piece of work, under its story" "$RULES/technical-page.md"
assert "one row for each piece of work" "$?" "no rule for a row each"

printf "\nTest group: no rules file, no output\n"

mkdir -p "$TMPDIR/hooks"
cp -R "$BUILT/claude/hooks/." "$TMPDIR/hooks/"
absent="$(cd "$TMPDIR" && printf '%s' "$payload" | bash "$TMPDIR/hooks/load-rules.sh" 2>/dev/null)"
status="$?"

[ "$status" = "0" ]
assert "it exits 0 with no rules beside it" "$?" "exited $status"

[ -z "$absent" ]
assert "it prints nothing with no rules beside it" "$?" "printed '$absent'"

printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]
