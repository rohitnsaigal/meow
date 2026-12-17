# ADR 0001: Repository layout

- **Status:** Proposed
- **Date:** 2026-12-16

## Summary

In the context of a one-person C++/Python project, facing changes that cut across both languages,
we decided for a monorepo and against one repo per component, to keep cross-language changes in
one PR, accepting that CI and tooling must handle both languages.

## Context

Meow is built by one person. It has parts in two languages that change together: a C++ real-time
controller, Python nodes (supervisor, vision, audio), a Python simulator, and a wire protocol that
both languages implement. Changing one message touches C++, Python, and the protocol spec at once.

The project is also preparation for a controls software role, so the layout should follow common
industry practice and be easy to explain.

Three questions need answering:

- How many repositories, and how the top level is organized.
- How C++ headers and implementation are laid out.
- Where Python code shared by the nodes and the simulator lives.

## Decision

We will use a single repository with one top-level folder per component:

```
meow/
├── controller/          C++ real-time controller
│   ├── include/meow/    public headers
│   ├── src/             implementation
│   ├── app/             main()
│   └── tests/           GoogleTest unit tests
├── protocol/            wire protocol spec, shared by C++ and Python
├── pylib/               shared Python: protocol encode/decode, validation
├── nodes/               Python processes: supervisor, vision, audio
├── sim/                 Python simulator
├── docs/adr/            architecture decision records
└── scripts/             helper scripts
```

- C++ uses a split layout: public headers in `controller/include/meow/`, implementation in
  `controller/src/`. Code includes headers as `"meow/<name>.hpp"`, so the `meow/` prefix avoids
  clashes with other libraries.
- Python code used by both `nodes/` and `sim/` lives in a top-level `pylib/`.

## Options considered

### Repository structure

1. **Monorepo, one folder per component (chosen).**
   - Pros: a protocol change lands in one PR and one CI run. One place for docs and history.
   - Cons: tooling and CI must handle both C++ and Python.
2. **One repository per component (polyrepo).**
   - Pros: each part can be versioned and released on its own, with smaller, focused CI.
   - Cons: a protocol change needs coordinated PRs across repos and version pinning between them.
   - Rejected because: too much overhead for one developer. Parts that may grow into their own
     projects (the labeling setup, ML training) can be extracted later if needed.
3. **One flat `src/` for everything.**
   - Pros: simplest to start.
   - Cons: mixing C++ and Python makes build tools, linters, and boundaries harder to reason about.
   - Rejected because: it stops being manageable after a handful of files.

### C++ header layout

1. **Split: `include/meow/` and `src/` (chosen).**
   - Pros: CMake enforces the boundary (`include/` public, `src/` private), so `app/` and `tests/`
     can only use the public interface. The most common layout in open-source C++ libraries.
   - Cons: each module's header and `.cpp` live in different folders.
2. **Merged: each `.hpp` next to its `.cpp`.**
   - Pros: easier to navigate. Used by Google's Abseil.
   - Cons: nothing in the build stops other code from including internal headers.
   - Rejected because: keeping internals private would rely on convention instead of the build.

### Shared Python code

1. **Top-level `pylib/` (chosen).**
   - Pros: `nodes/` and `sim/` both import it, and neither depends on the other.
   - Cons: one more top-level folder.
2. **`nodes/common/`.**
   - Pros: sits next to most of the code that uses it.
   - Cons: `sim/` would import from inside `nodes/`, though the simulator isn't a node.
   - Rejected because: it hides that the code is shared.

## Consequences

- **Good:** cross-language changes are one PR. The controller's public interface is explicit and
  enforced by the build. The nodes and the simulator share one Python protocol implementation.
- **Bad:** CI and dev tooling must support two languages. Each C++ module spans two folders.
  `pylib/` must be set up as an importable package (MM-178).
- **Revisit if:** a component needs its own release cycle or outside contributors (most likely the
  labeling or ML work). It would then move to its own repository, with a new ADR.
