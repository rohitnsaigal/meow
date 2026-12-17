# Contributing

This document explains how every change gets into this repo. `main` is protected, so all changes go through a pull request.

## Workflow at a glance

1. Pick up a Linear sub-issue.
2. Create a branch using the issue's branch name.
3. Make small, focused commits using Conventional Commits.
4. Open a PR that links the issue. CI must pass.
5. Review the diff, then squash merge into `main`.

This repo uses **trunk-based development**: `main` is the single long-lived branch, and every other branch is short-lived and merges back quickly.

## Branches

- **One branch per Linear sub-issue.** Don't mix unrelated work on one branch.
- **Use Linear's branch name.** Copy it from the issue (for example, `rohitnsaigal/mm-123-short-name`). This links commits and PRs back to the issue automatically.
- **Keep branches short-lived.** Merge within a day or two. If a branch is going to take longer, split the issue into smaller pieces.
- **Never commit directly to `main`.** Branch protection blocks this anyway.

## Commits

Use [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>: <short summary in the imperative mood>
```

| Type       | Use it for                                          |
|------------|-----------------------------------------------------|
| `feat`     | A new feature                                       |
| `fix`      | A bug fix                                           |
| `test`     | Adding or changing tests                            |
| `build`    | Build system or dependency changes                  |
| `ci`       | CI configuration                                    |
| `docs`     | Documentation only                                  |
| `refactor` | A code change that neither fixes a bug nor adds a feature |
| `chore`    | Maintenance that doesn't fit the types above        |

Examples:

```
feat: add GPS location endpoint
fix: handle missing timestamp in tracker payload
docs: add CONTRIBUTING.md
```

Keep each commit **small and focused**: one logical change per commit.

## Pull requests

- **Title** includes the issue ID, for example `MM-165: Add CONTRIBUTING.md`.
- **Description** includes `Closes MM-<number>` so Linear closes the issue when the PR merges.
- **Size:** under about 300 changed lines. Bigger changes get split into several PRs.
- **CI must pass** before merging.
- **Squash merge only.** Each PR becomes one commit on `main`, which keeps the history linear.

## AI-assisted changes

If an AI agent helped write the change:

- The PR description says **what the agent did** (for example, "Agent wrote the initial tests; I rewrote the error handling").
- **Every line is reviewed by me before merging.** Agent-written code meets the same bar as hand-written code.

## Dependencies

**No new dependencies without a reason.** If a PR adds a dependency, the description explains why it's needed and why existing code or the standard library isn't enough.