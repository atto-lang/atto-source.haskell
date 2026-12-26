# atto-source.haskell architecture

Status: **scaffold** (2026-12-25). Nothing here is implemented beyond the fail-closed stub.

## Pipeline

```text
Atto source -> Megaparsec CST -> typed HIR -> effect/ownership/session inference -> Atto MIR -> textual LLVM IR -> native
```

## What is shared, what is unique

| Layer | Source |
|---|---|
| Grammar and semantics | atto-spec (normative) |
| Portable core/alloc/std `.atto` | atto-common-source |
| Target profiles and capability limits | atto-target-profiles |
| Runtime root, scheduler, actor heaps (C ABI) | OresVM / ores-scheduler, consumed through the common native C ABI |
| Intermediate representation | A versioned Atto MIR interchange; until one is ratified, consume the typed linked IR contract (`atto-spec/language/typed-linked-ir-v1.md`) and record the exact schema version |
| **Unique to this repository** | **cabal**, **Megaparsec** (or Alex/Happy), **SBV** for SMT queries, **Liquid Haskell** ideas for refinements, **QuickCheck**/**Hedgehog** for property tests. Native emission as textual LLVM IR; verify `llvm-hs` maintenance and LLVM version support before depending on it. |

The long-term goal is that frontends and backends combine through the MIR interchange (for example an OCaml frontend with a GCC backend), so this repository should keep its frontend and backend halves separable.

## Milestones

0. M0 scaffold and fail-closed stub (this PR).
1. M1 parser for the declaration/expression subset; diagnostics-v1 parity on syntax fixtures.
2. M2 effect inference prototype for `susp`/`spawns`/`throws`; compare inferred effects with spec examples.
3. M3 session-type checking for actor protocols (spec verified-actor-session work); QuickCheck generators for well-typed programs used to fuzz the other compilers.

## Risks and constraints

- Research compiler: features land here first as experiments and must be specified in atto-spec before other compilers implement them.
- `llvm-hs` has historically lagged LLVM releases; textual IR avoids the dependency.

## Evidence rules

Each milestone is complete only with executed positive and negative fixtures recorded in atto-platform-conformance (exact head, toolchain, target, executed steps). Golden-file or host-only tests are useful but are not guest-execution evidence.
