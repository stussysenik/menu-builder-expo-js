# Build Interactive Editor and TV Publish

## Why

`establish-studio-foundation` locks the substrate — the restaurant domain model, Convex
system-of-record, SwiftData offline mirror, device presets, theming — and explicitly **defers the
typography solver, PDF + TV export, and watermarking** to follow-on changes. This is that follow-on:
it turns the read-only canvas into a **tactile editor you are actually in control of**, makes the
data **legible instead of a black box**, and ships the **north-star outcome — live TV boards** at
`menu.fulala.cz/tv-info`, `/tv-dumplings`, `/tv-noodles` rendered from real Convex data.

Driving decisions from design discussion:
- The statechart's Region B interaction modes are marked **"NOT BUILT"**. The editor today is a
  read-only projection; the actual drag/snap/select/text tools do not exist yet.
- We want **infinite undo by default**. Modeled correctly, undo history and the sync stream are the
  **same append-only log** — so the foundation's mutation queue and the editor's undo stack unify
  into one structure instead of two.
- The owner must be able to **see and manage the data**, not trust a native blob. This needs an
  **open document format** (plain JSON) and a **live read-only inspector**.
- The TV boards are **live web routes**, not exported files. Render is therefore a **third rasterizer**
  over the same design JSON, fed by live Convex data; a price change must update the TV without a
  re-export.
- **Watermark must be on by default** and impossible to strip by editing — so it belongs at the
  single render chokepoint, gated by one entitlement, as a property of the export not the document.

## What Changes

- **editor-history**: every edit is a `Command` value applied to the immutable `MenuCore` document,
  recorded in an append-only log that is the source of truth. Infinite, persisted undo/redo is log
  navigation. This log IS the sync stream (it subsumes the foundation's mutation queue).
- **editor-interaction**: build the Region B tools — Placing / Browsing / Selected / Dragging /
  Resizing / TextEditing — over the tested `MenuCore` snap solver, with live guides and haptics. One
  active mode at a time; tactile and satisfying.
- **document-package**: a `.menu` file-wrapper package storing the document + command log as **plain
  JSON** and **copied-in images** (own your bytes; security-scoped bookmarks only at import). Versioned
  schema with pure migration functions.
- **data-inspector**: a thin **read-only localhost web inspector** (the tldraw-live widget pattern)
  that renders the document tree and the command-log history timeline with time-travel scrubbing.
- **export-render**: **one layout, many rasterizers** from the same JSON design — print PDF
  (CoreGraphics), high-res image (`ImageRenderer`), and a **live web render route** for TV boards. A
  single render chokepoint applies a **default-on watermark** removable only by a StoreKit entitlement.
- **platform-shell**: **SwiftUI multiplatform with Mac in the lead** (menu bar, open/save panels,
  precise pointer), iOS/iPadOS from the same `MenuCore` + views.

Deferred to follow-on changes (captured in `design.md` roadmap), **not built here**: the **Notion-like
reactive web management console** (CRUD over Documents / Versions / Exports / Assets on Convex,
read-only on content). The log + artifact metadata are designed to be syncable from day one so that
console is a new adapter, not a rewrite.

## Impact

- Affected specs (new capabilities): `editor-history`, `editor-interaction`, `document-package`,
  `data-inspector`, `export-render`, `platform-shell`.
- Affected code: `MenuCore` (Command + log, render-spec extraction), `MenuBuilder` (interaction
  controllers, file-wrapper document, exporters, multiplatform target, localhost inspector bridge).
- Depends on: `establish-studio-foundation` (domain model, Convex client, device presets). The command
  log replaces/absorbs that change's mutation queue (task 4.5).
- New surfaces: a localhost web inspector (static web app + WS bridge); a web TV render route that
  consumes published design JSON + live Convex data (integrates with `stussysenik/fulala-live-menu`).
- New dependencies: StoreKit (watermark entitlement). No new editing-core dependency — the engine
  stays pure Swift.
