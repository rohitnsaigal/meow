#!/bin/bash
# Project checks: build and run tests. Exit 0 = all passed, non-zero = something failed.
# Run it yourself any time:  scripts/check.sh
# The agent's Stop hook runs it before the agent is allowed to finish.
#
# This is the one place to change when the build grows:
# MM-176 (CMake build presets) and MM-177 (clang-format / clang-tidy)
# replace the placeholder build below with the real thing.

set -u
cd "$(dirname "$0")/.." || exit 1
failed=0

step() { echo "==> $1"; }

# --- Build (placeholder until CMake) ---
step "Build hello.cpp"
mkdir -p build
if ! c++ -std=c++20 -Wall -Wextra -Werror hello.cpp -o build/hello; then
  echo "Build failed." ; failed=1
fi

# --- Tests ---
if [ $failed -eq 0 ]; then
  step "Smoke test: run build/hello"
  ./build/hello >/dev/null || { echo "build/hello exited with an error."; failed=1; }
fi

# Hook unit tests: the safety hooks must keep working.
for t in .claude/hooks/test-*.sh; do
  [ -x "$t" ] || continue
  step "Hook tests: $t"
  "$t" || failed=1
done

if [ $failed -eq 0 ]; then echo "All checks passed."; else echo "Checks FAILED."; fi
exit $failed
