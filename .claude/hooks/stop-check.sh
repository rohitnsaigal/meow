#!/bin/bash
# Stop hook: before the agent finishes, run scripts/check.sh.
# If checks fail, exit 2 so the agent keeps working, and send it the failures on stderr.
# Claude Code stops re-blocking after 8 failures in a row, so this can't loop forever.

PROJECT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
CHECK="$PROJECT/scripts/check.sh"
INPUT=$(cat)

# No checks set up yet: nothing to enforce.
[ -x "$CHECK" ] || exit 0

# Skip when nothing changed (for example, the agent only answered a question).
if [ -z "$(git -C "$PROJECT" status --porcelain 2>/dev/null)" ]; then
  exit 0
fi

if OUT=$("$CHECK" 2>&1); then
  exit 0
fi

ACTIVE=$(printf '%s' "$INPUT" | jq -r '.stop_hook_active // false' 2>/dev/null)
{
  echo "scripts/check.sh failed, so you can't finish yet. Fix the failures below, then try again."
  [ "$ACTIVE" = "true" ] && echo "(This is a repeat failure. If you can't fix it, explain what's blocking you instead of retrying the same thing.)"
  echo "--- last 60 lines of output ---"
  printf '%s\n' "$OUT" | tail -n 60
} >&2
exit 2
