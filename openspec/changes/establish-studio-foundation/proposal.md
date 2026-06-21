# Establish Studio Foundation

## Why

We have a proven pure core (`MenuCore`: document model + snap engine, 6 tests green) and a
light-theme-first SwiftUI projection. Before piling on features we must lock the load-bearing,
expensive-to-retrofit decisions: **how menus sync and are owned (Convex), how the document models
the real restaurant domain, how the canvas derives from a device/aspect-ratio database, how brand
theming works, and how we keep a Storybook-style component catalog from day one.**

Research findings driving this:
- Convex has an official but **online-only** Swift client (`ConvexMobile` v0.8.1): live subscriptions,
  auth (Clerk), multi-tenancy — but **no durable offline writes / optimistic / local cache**. So
  offline-first must come from a **local SwiftData mirror + a mutation queue we own**. (fulala itself runs on Convex.)
- The fulala TV menu is **portrait 9:16, 1080×1920, single non-scrolling page**, tri-lingual item blocks,
  `priceTiers`, `readyForDisplay` gating — a concrete schema to fold in.
- The market white-space is **pre-solved typography** and **one document → PDF + portrait-TV**; nobody owns both.

## What Changes

- **menu-document**: evolve the model into the real restaurant domain — categories → items tree, tri-lingual
  names, `priceTiers`, allergens, display flags, `readyForDisplay` — with an `id → node` hash index.
- **sync**: Convex as system-of-record with per-restaurant ownership; a local SwiftData mirror for full
  offline read/edit; a durable mutation queue that replays on reconnect; live subscriptions; OIDC (Clerk) auth.
- **canvas-devices**: a data-driven device/aspect-ratio database (print + TV 9:16 portrait + more) that
  supplies canvas presets, scale, and zoom; a 60/120fps performance budget (addresses the reported lag).
- **theming**: bring-your-own brand colors deriving a full palette; light-theme-first; a default **human/person app icon**.
- **component-catalog**: a Storybook-style in-app component gallery with isolated states, plus `#Preview` fixtures per component.

Deferred to follow-on changes (captured in design.md roadmap): the **typography solver**, **PDF + TV export**,
and **watermarking**. They layer on this foundation and are cheaper to add later.

## Impact

- Affected specs (new capabilities): `menu-document`, `sync`, `canvas-devices`, `theming`, `component-catalog`.
- Affected code: `MenuCore` (model evolution), `MenuBuilder` (SwiftData mirror, Convex client, canvas, theming, catalog).
- New dependencies: `ConvexMobile` (SwiftPM), a Clerk OIDC integration, SwiftData. CRDT (Loro) kept as a future option.
