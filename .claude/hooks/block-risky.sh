#!/bin/bash
# PreToolUse hook: blocks edits to protected paths and dangerous shell commands.
# Claude Code sends the tool call as JSON on stdin.
# Exit 0 = no decision (normal permission rules apply).
# Exit 2 = block; the message on stderr is shown to the agent.

block() {
  echo "Blocked by hook: $1 Stop and ask the user to do this themselves." >&2
  exit 2
}

# Fail closed: if we can't read the input, block rather than allow.
command -v jq >/dev/null 2>&1 || block "jq is not installed, so the safety hook can't check this action."
INPUT=$(cat)
TOOL=$(printf '%s' "$INPUT" | jq -er '.tool_name') || block "the hook could not read its input."

# --- File edits: protected paths ---------------------------------------------
# file_path is absolute for Write/Edit; NotebookEdit uses notebook_path.
FILE=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // .tool_input.notebook_path // ""')
if [ -n "$FILE" ] && [ "$TOOL" != "Read" ]; then
  case "$FILE" in
    */.claude/*|.claude/*) block "$FILE is inside .claude/, which holds the agent's own rules." ;;
    */.github/*|.github/*) block "$FILE is inside .github/ (CI, PR template, CODEOWNERS)." ;;
    */CLAUDE.md|CLAUDE.md) block "$FILE holds the agent's instructions." ;;
    */CODEOWNERS|CODEOWNERS) block "$FILE controls who must review changes." ;;
  esac
fi

# --- Shell commands: dangerous patterns --------------------------------------
if [ "$TOOL" = "Bash" ]; then
  CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // ""')
  # Start of command or after a shell separator / whitespace.
  S='(^|[;&|(`[:space:]])'

  # rm with both recursive and force flags, in any order or combination.
  if printf '%s' "$CMD" | grep -Eq "${S}rm[[:space:]]" &&
     printf '%s' "$CMD" | grep -Eq "${S}rm[[:space:]].*(-[a-zA-Z]*[rR]|--recursive)" &&
     printf '%s' "$CMD" | grep -Eq "${S}rm[[:space:]].*(-[a-zA-Z]*f|--force)"; then
    block "recursive force delete (rm -rf)."
  fi

  # Force push: --force, --force-with-lease, -f, or a +refspec.
  if printf '%s' "$CMD" | grep -Eq "${S}git[[:space:]]([^;&|]*[[:space:]])?push([[:space:]]|$)"; then
    if printf '%s' "$CMD" | grep -Eq "[[:space:]](--force|--force-with-lease|-f)([[:space:]=]|$)|[[:space:]]-[a-zA-Z]*f[a-zA-Z]*([[:space:]]|$)|[[:space:]]\+[^[:space:]]"; then
      block "force push rewrites shared history."
    fi
  fi

  # Downloading a script and piping it straight into a shell.
  if printf '%s' "$CMD" | grep -Eq "(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z|da)?sh([[:space:]]|$)"; then
    block "piping a download into a shell runs unreviewed code."
  fi

  # sudo anywhere in the command.
  if printf '%s' "$CMD" | grep -Eq "${S}sudo([[:space:]]|$)"; then
    block "sudo runs commands as administrator."
  fi
fi

exit 0
