#!/usr/bin/env bash
# test-skill-size.sh — fail when a SKILL.md reaches 20,000 bytes.
# start-brainstorm has two tighter limits of its own, described below.
#
# After compaction, Claude Code re-attaches each skill cut off at 20,000
# characters, so rules past that point are lost for the rest of the session.
#
# Usage: test-skill-size.sh [skills-dir]   (default: the repo's skills/)
set -uo pipefail

LIMIT=20000
TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${1:-$TEST_DIR/../skills}"

# Known exceptions, each with its reason. Remove an entry once the skill fits.
exception_reason() {
  case "$1" in
    briefing) echo "pending simplification to Git, GitHub and the Project Map" ;;
    learn) echo "pending removal from sync or disable-model-invocation" ;;
    *) return 1 ;;
  esac
}

fail=0
checked=0
for file in "$SKILLS_DIR"/*/SKILL.md; do
  [ -f "$file" ] || continue
  name="$(basename "$(dirname "$file")")"
  size="$(wc -c <"$file" | tr -d ' ')"
  checked=$((checked + 1))
  if [ "$size" -ge "$LIMIT" ]; then
    if reason="$(exception_reason "$name")"; then
      printf '  skip %s (%s bytes): %s\n' "$name" "$size" "$reason"
    else
      printf '  FAIL %s is %s bytes; the limit is under %s\n' "$file" "$size" "$LIMIT"
      fail=$((fail + 1))
    fi
  fi
done

# start-brainstorm keeps the rules for every turn at the start of its body,
# because a harness that cuts a long skill keeps the start. Its whole SKILL.md
# is under 12,000 bytes, and the first heading that may be lost to a cut at
# 8,000 bytes starts at or before that byte. Both counts are UTF-8 bytes.
BRAINSTORM_LIMIT=12000
CUT=8000
CUT_HEADING='## Record and review'
brainstorm="$SKILLS_DIR/start-brainstorm/SKILL.md"
if [ -f "$brainstorm" ]; then
  size="$(wc -c <"$brainstorm" | tr -d ' ')"
  if [ "$size" -ge "$BRAINSTORM_LIMIT" ]; then
    printf '  FAIL %s is %s bytes; the limit is under %s\n' "$brainstorm" "$size" "$BRAINSTORM_LIMIT"
    fail=$((fail + 1))
  fi
  # grep -b prints the 0-based byte offset of the line; LC_ALL=C counts bytes.
  offset="$(LC_ALL=C grep -b -x -e "$CUT_HEADING" "$brainstorm" | head -n 1 | cut -d: -f1)"
  if [ -z "$offset" ]; then
    printf '  FAIL %s has no "%s" heading\n' "$brainstorm" "$CUT_HEADING"
    fail=$((fail + 1))
  elif [ "$offset" -ge "$CUT" ]; then
    printf '  FAIL %s: "%s" starts at byte %s; it must start at or before byte %s\n' \
      "$brainstorm" "$CUT_HEADING" "$((offset + 1))" "$CUT"
    fail=$((fail + 1))
  fi
fi

if [ "$checked" -eq 0 ]; then
  echo "No SKILL.md found under $SKILLS_DIR"
  exit 1
fi
echo "Checked $checked skills, $fail size checks failed"
[ "$fail" -eq 0 ]
