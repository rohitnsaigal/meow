#!/bin/bash
# PostToolUse hook: runs clang-format on a C/C++ file right after the agent edits it.
# Uses the project's .clang-format. Until that file exists (MM-177), or if
# clang-format isn't installed, this does nothing.
# Exit 0 = fine. Exit 2 = formatting failed; the message on stderr goes to the agent.
# The edit itself already happened either way.

# Formatting is a convenience, not a safety check, so missing tools never block.
command -v jq >/dev/null 2>&1 || exit 0
command -v clang-format >/dev/null 2>&1 || exit 0

FILE=$(jq -r '.tool_input.file_path // ""' 2>/dev/null)
[ -n "$FILE" ] && [ -f "$FILE" ] || exit 0

# Only C and C++ sources and headers.
case "$FILE" in
  *.c|*.cc|*.cpp|*.cxx|*.h|*.hh|*.hpp|*.hxx|*.ipp) ;;
  *) exit 0 ;;
esac

# --style=file finds the nearest .clang-format above the file.
# --fallback-style=none means: if there's no config, change nothing.
if ! ERR=$(clang-format -i --style=file --fallback-style=none "$FILE" 2>&1); then
  echo "clang-format failed on $FILE: $ERR" >&2
  exit 2
fi
exit 0
