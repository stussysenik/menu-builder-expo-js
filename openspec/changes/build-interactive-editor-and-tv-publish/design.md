# Design — Build Interactive Editor and TV Publish

## Context

The foundation gives us a pure model and a sync substrate but a read-only canvas. This change builds
the authoring experience and the publish pipeline on top, while keeping the philosophy from
`project.md`: data-oriented, immutable, UI is a pure projection of state.

## The load-bearing idea: one append-only log

Model every edit as a `Command` value (`insertNode`, `moveNode`, `setPriceTier`, `bindSlot`, …)
applied to the immutable document to produce a new document. Record commands in an append-only log.

This single structure yields three things that were otherwise three subsystems:

| Need | How the log satisfies it |
| --- | --- |
| Infinite undo/redo | A cursor moving along the log; "infinite" = the log is persisted in the package |
| Sync | Ship the same log to Convex; it subsumes the foundation's durable mutation queue (task 4.5) |
| Inspector / time-travel | The web inspector renders the log and the document derived from it |

Consequence: **undo, sync, and the inspector are the same data, not three features.** This is the
main reason to do the log now rather than retrofit undo later.

### Conflict / merge

Phase 1 stays single-writer-per-document with last-write-wins per field on replay (consistent with the
foundation's sync spec). The log is append-only with stable command IDs so a future CRDT/merge layer
(Loro is already noted as a foundation option) can be slotted in without changing the editor.

## Layering: local-first core vs reactive Convex edges

Two surfaces want two data shapes, and conflating them is the trap:

- **Editing core** — offline, immutable, instant, native. Source of truth for *content*. Stays pure
  Swift; no Convex dependency in the engine.
- **Reactive edges** — the live TV render routes and (Phase 2) the management console. These want
  live queries + CRUD over a server DB. **This is exactly Convex's sweet spot.**

So Convex is the **wrong tool for the editing core and the right tool for the render/console edges.**
We layer them rather than choose:

```
NATIVE APP (Mac-led)  --command log + document-->  local .menu package (source of truth, offline)
        |  publish: design render-spec + bound data + log  -->  Convex (foundation client)
        v
WEB TV ROUTES  /tv-info /tv-dumplings /tv-noodles  --reactive render from Convex--> live boards
WEB CONSOLE (Phase 2)  --reactive CRUD over Documents/Versions/Exports/Assets-->
```

## Render: one layout, many rasterizers

`MenuCore` computes a **render-spec** (resolved geometry + type + slot bindings) once from the JSON
design. Thin backends paint it:

1. **PDF** — CoreGraphics PDF context: vector, real selectable text, print/CMYK-capable.
2. **Image** — SwiftUI `ImageRenderer` at device-preset scale (TV 1080×1920 portrait, 4K).
3. **Web TV route** — a web renderer consumes the published render-spec JSON + live Convex data and
   paints the portrait 9:16 single-page board reactively.

All three pass through one chokepoint that applies the watermark.

### Why the watermark lives in the chokepoint

The watermark is a **property of the export, not the document**. Placing it as the final compositing
pass in the single render chokepoint means: it is **default on**, there is exactly **one place** it can
be disabled (a StoreKit entitlement flag), and **editing the document can never strip it** — there is
no watermark field in the document to remove.

## Legibility: not a black box

- **Format:** `.menu` is a file-wrapper (package directory) containing `document.json`, `log.json`,
  and an `images/` folder with copied-in assets. Open it in any editor; diff it in git. A
  `schemaVersion` field plus pure `migrate(vN) -> vN+1` functions handle evolution. Migration proves
  the format *evolves*; the inspector below proves you can *see* it.
- **Inspector:** the native app runs a tiny localhost WS bridge (same pattern as the already-running
  tldraw-live widget on `:4000`) publishing the document + log. A static web app renders the node tree
  and a history timeline you can scrub. **Read-only**; the native app remains the only writer.

## Platform

SwiftUI multiplatform, one target set sharing `MenuCore` and the views; fork only affordances
(`NSOpenPanel`/menu bar/precise pointer on macOS; `PhotosPicker`/touch on iOS). Mac leads because it is
the power surface; iPad/iOS fall out of the same projection.

## TV publish — north-star integration

The Mac app designs a **template** whose elements bind to **data slots** (e.g. `dumplings`, `noodles`,
`info`). Publish pushes the render-spec + bound slot data to Convex. The web routes at
`menu.fulala.cz/tv-*` subscribe and render. Reference: `stussysenik/fulala-live-menu` is the canonical
Convex TV-menu model (portrait 9:16, 1080×1920, single non-scrolling page, `priceTiers`,
`readyForDisplay` gating). A price edit in the app → log entry → Convex → live TV update.

Open question (resolve at apply time): whether the web render route lands in this repo or in the
`fulala-live-menu` repo. The Swift-side contract (published render-spec JSON shape) is specified here
regardless, so either placement consumes the same contract.

## Phase 2 roadmap — NOT built in this change

A **Notion-like reactive web management console**: CRUD over `Document`, `Version`, `Export`, `Asset`
entities on Convex, with live views; read-only on menu *content*, full CRUD on the *meta-entities*.
Because the log and artifact metadata are JSON with stable IDs and append-only from day one, this
console is a **new reactive adapter over existing data, not a rewrite**.

## Alternatives considered

- **Non-Swift engine (e.g. Nim/Rust core):** rejected. `MenuCore` already is the engine and is
  correct; a foreign core severs us from CoreText/CoreGraphics/PDFKit/ImageIO — the exact frameworks
  the typography and export quality depend on — for no performance gain on a few-hundred-shape document.
- **Convex as the editing source of truth:** rejected for the core (online-only Swift client, no
  durable offline writes per foundation research); kept for the reactive edges.
- **Retrofit undo later:** rejected; unifying undo + sync + inspector into one log is far cheaper to
  establish now than to bolt on after the editor exists.
- **Watermark as a document field:** rejected; it would be editable/strippable. Chokepoint-only.
