# Design — Studio Foundation

## Context

Native Swift/SwiftUI iPad app, pure `MenuCore` model already in place. We are committing the
architecture-critical decisions that are expensive to change later. Three of them deserve reasoning.

## Decision 1 — Sync: Convex as system-of-record + local mirror (not plain Convex, not pure CRDT yet)

**Finding.** `ConvexMobile` (get-convex/convex-swift, v0.8.1) gives live subscriptions, Clerk auth, and
multi-tenancy, but **no durable offline writes, no optimistic updates, no persisted local cache**. The
official offline path (PowerSync↔Convex) is experimental as of June 2026.

**Options considered.**
- **A. Plain Convex.** Rejected: fails the core "edit fully offline" promise.
- **B. Local-first CRDT (Loro/Automerge) + Convex as relay.** Best for real-time co-editing, but heavy for v1;
  premature until multi-user editing is a proven need.
- **C. Convex system-of-record + SwiftData local mirror + a durable mutation queue we own.** Chosen.

**Why C.** It leverages Convex's strengths (reactivity, auth, tenancy — and matches fulala's stack) while
making the **on-device SwiftData store the thing the editor reads/writes**, so offline is real. A persisted
queue replays mutations on reconnect with **last-write-wins per field + timestamp** (sufficient for
single-author menu editing). The `MenuDocument` value model stays **CRDT-ready** (stable node ids, field-level
granularity) so we can swap in Loro for option B later without a rewrite.

**Conflict model.** Single editor per restaurant in v1 → LWW per field is safe. Multi-author is out of scope here.

## Decision 2 — Canvas geometry comes from a device database, and performance is a budget

**Device database.** Canvas presets (print US Letter/A4, **TV 9:16 1080×1920 portrait**, future device ratios)
are **data, not hardcoded constants** — a `DevicePreset` table the user said should drive scale/zoom/aspect "from
the database of all the devices." This makes adding a new screen a data row, not a code change.

**Performance ("insane lag").** The reported lag is almost certainly avoidable SwiftUI cost: `GeometryReader`
re-layout storms, large `.shadow` on a scaled view, and re-rendering the whole canvas on every change. Budget:
**60fps (120 on ProMotion)**, achieved by `drawingGroup()` on the paper layer, stable `ForEach` identity, scoped
observation (only the dragged node re-renders), and replacing `GeometryReader`+`scaleEffect` with a single
canvas transform. The Metal renderer is the long-term answer but the SwiftUI path must already be smooth.

## Decision 3 — Component catalog ("Storybook") from day one

SwiftUI has no Storybook; the native equivalent is an **in-app catalog screen** that lists every component in its
isolated states, backed by the same `#Preview` fixtures. Cheap, improves DX, and the user wants it from day one.

## Data structures

`MenuDocument` becomes a **tree** (categories → items) plus an **`id → node` hash index** for O(1) lookup,
hit-testing, and selection — replacing linear scans over a flat array. Discrete, value-typed, JSON-serializable.

## Roadmap (follow-on changes, not specified here)
- `typography-solver` — pre-solved spacing/kerning/baseline rhythm (the wedge).
- `export` — PDF + portrait-TV (9:16) from one document.
- `watermark` — brand/trial watermark overlay.
- Metal canvas renderer; multi-author CRDT (Loro) if co-editing is validated.

## Open questions
- Clerk vs Convex Auth vs WorkOS for the OIDC provider — defaulting to **Clerk** (native Convex+Swift integration).
- Exact LWW granularity (per-node vs per-field) — defaulting to per-field with timestamps.
