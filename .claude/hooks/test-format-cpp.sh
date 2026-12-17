#!/bin/bash
# Unit tests for format-cpp.sh. Run: ./test-format-cpp.sh
# Builds throwaway projects in a temp folder and checks what the hook does.

HOOK="$(cd "$(dirname "$0")" && pwd)/format-cpp.sh"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
pass=0; fail=0
ok()  { pass=$((pass+1)); }
bad() { fail=$((fail+1)); echo "FAIL: $1"; }
run() { jq -nc --arg p "$1" '{tool_name:"Edit", tool_input:{file_path:$p}}' | "$HOOK" 2>/dev/null; }

MESSY='int main(){int x=1;return x;}'

if ! command -v clang-format >/dev/null; then
  echo "clang-format not installed: skipping formatting tests (the hook is a no-op)."
  exit 0
fi

# With a .clang-format: C++ files get formatted.
mkdir -p "$TMP/styled/src"
echo "BasedOnStyle: LLVM" > "$TMP/styled/.clang-format"
printf '%s\n' "$MESSY" > "$TMP/styled/src/a.cpp"
run "$TMP/styled/src/a.cpp"; code=$?
[ $code -eq 0 ] && ! grep -qF "$MESSY" "$TMP/styled/src/a.cpp" && ok || bad "formats .cpp when config exists"

printf '%s\n' "$MESSY" > "$TMP/styled/src/a.hpp"
run "$TMP/styled/src/a.hpp"
! grep -qF "$MESSY" "$TMP/styled/src/a.hpp" && ok || bad "formats .hpp headers"

# Non-C++ files are never touched.
printf '%s\n' "$MESSY" > "$TMP/styled/notes.md"
run "$TMP/styled/notes.md"
grep -qF "$MESSY" "$TMP/styled/notes.md" && ok || bad "leaves .md files alone"

# Without a .clang-format: nothing changes.
mkdir -p "$TMP/plain"
printf '%s\n' "$MESSY" > "$TMP/plain/a.cpp"
run "$TMP/plain/a.cpp"; code=$?
[ $code -eq 0 ] && grep -qF "$MESSY" "$TMP/plain/a.cpp" && ok || bad "no config = no changes"

# Missing file or no path: exits 0 quietly.
run "$TMP/does-not-exist.cpp"; [ $? -eq 0 ] && ok || bad "missing file exits 0"
echo '{"tool_name":"Edit","tool_input":{}}' | "$HOOK"; [ $? -eq 0 ] && ok || bad "no path exits 0"

# Broken config: reports back to the agent with exit 2.
mkdir -p "$TMP/broken"
echo "BasedOnStyle: [not valid" > "$TMP/broken/.clang-format"
printf '%s\n' "$MESSY" > "$TMP/broken/a.cpp"
run "$TMP/broken/a.cpp"; [ $? -eq 2 ] && ok || bad "broken config exits 2"

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
