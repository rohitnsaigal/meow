#!/bin/bash
# Unit tests for stop-check.sh. Run: ./test-stop-check.sh
# Builds throwaway git repos with fake check scripts and checks the hook's exit code.

HOOK="$(cd "$(dirname "$0")" && pwd)/stop-check.sh"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
pass=0; fail=0
expect() {  # expect <code> <description> <project dir> [stop_hook_active]
  printf '{"hook_event_name":"Stop","stop_hook_active":%s}' "${4:-false}" |
    CLAUDE_PROJECT_DIR="$3" "$HOOK" >"$TMP/out" 2>&1
  got=$?
  if [ "$got" -eq "$1" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2 (expected $1, got $got)"; cat "$TMP/out"; fi
}
repo() {  # repo <name> <check.sh body or "none"> <dirty: yes/no>
  d="$TMP/$1"; mkdir -p "$d/scripts"; git -C "$d" init -q
  git -C "$d" -c user.email=t@t -c user.name=t commit -q --allow-empty -m init
  if [ "$2" != "none" ]; then printf '#!/bin/bash\n%s\n' "$2" > "$d/scripts/check.sh"; chmod +x "$d/scripts/check.sh"
    git -C "$d" add -A; git -C "$d" -c user.email=t@t -c user.name=t commit -q -m check; fi
  [ "$3" = yes ] && echo change > "$d/file.txt"
  echo "$d"
}

expect 0 "checks pass"                 "$(repo pass 'echo ok; exit 0' yes)"
expect 2 "checks fail -> keep working" "$(repo failing 'echo boom; exit 1' yes)"
expect 2 "repeat failure still blocks" "$TMP/failing" true
expect 0 "no changes -> skip"          "$(repo clean 'exit 1' no)"
expect 0 "no check.sh -> skip"         "$(repo none none yes)"

# The failure message reaches the agent.
printf '{"stop_hook_active":false}' | CLAUDE_PROJECT_DIR="$TMP/failing" "$HOOK" 2>"$TMP/err" >/dev/null
grep -q "boom" "$TMP/err" && pass=$((pass+1)) || { fail=$((fail+1)); echo "FAIL: output not sent to agent"; }

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
