# CLAUDE.md

## Project

Meow is a real-time pet tracking system written in C++20. It receives location data from trackers over the network and processes it in a real-time loop.

Read `CONTRIBUTING.md` for the full git workflow and PR rules. Don't duplicate it here.

## Layout

<!-- TODO: update as the project grows -->
- `hello.cpp`: dev environment smoke test (placeholder)
- `scripts/check.sh`: build + all tests; the single "is it working?" command
- `.claude/hooks/`: agent guardrail hooks and their tests
- `.github/`: PR template and CODEOWNERS
- `.vscode/`: editor build and debug config

## Build and test

- Run `scripts/check.sh`. It builds the code and runs every test, including the hook tests.
- Run it before saying a change is done. A hook also runs it automatically when you try to finish; if it fails, fix the failures before stopping.
- C++ files are formatted automatically after each edit. Don't reformat by hand.
- If a hook blocks an action ("Blocked by hook: …"), stop and ask me. Don't try another way around it.

Run the build and tests before saying a change is done.

## Workflow

- Work only on the current Linear issue's branch. Never commit to `main`.
- Keep commits small, one logical change each, using Conventional Commits (`feat:`, `fix:`, `test:`, `docs:`, etc.).
- Open a PR when the work is ready. Never merge it; I review and merge.
- In the PR description, say what you did, following `.github/pull_request_template.md`.

## C++ rules

- C++20.
- RAII for every resource. No raw `new` or `delete`; use `std::unique_ptr`, containers, or values.
- No allocation, locks, or I/O inside the real-time loop. Preallocate outside it.
- Bounds-check all input that comes from the network before using it.
- No `system()`, `popen()`, or other shell-outs.

## Hard rules

Ask me first before you:
- Add any new dependency (library, package, or tool).
- Add code that makes network calls.

Never:
- Read or write secrets, credentials, `.env*` files, or anything in `~/.ssh`.
- Edit `.claude/`, `.github/`, `CLAUDE.md`, or `CODEOWNERS`. If one of these needs a change, tell me and I'll make it.

If a rule blocks the task, stop and ask. Don't work around it.
