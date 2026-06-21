# Project: Menu Studio

A native iPad app for designing restaurant menus — Michelin-tier craft, Canva-level ease,
exported to both print PDF and portrait TV signage from one owned document.

## Positioning (zero-to-one wedge)
- **Pre-solved typography**: the app fixes spacing / kerning / rhythm automatically. No incumbent does this.
- **One document → PDF + portrait-TV (9:16)**: collapses the design-tool vs signage-vendor divide.
- **Ownership reframed**: your data, your files, no per-screen rent (Affinity going free in 2025 killed the price-based "own it" pitch).

## Stack
- **Model**: `MenuCore` — pure Swift package (UI-free, value types, fully tested).
- **View**: SwiftUI, light-theme-first, design-token driven, preview-first.
- **Controller**: `@Observable` editor controllers (state mutation, snap, haptics).
- **Sync**: Convex (system-of-record, reactivity, auth, multi-tenancy) + local SwiftData mirror for offline.
- **Render (later)**: Metal canvas for the high-performance tactile editor.

## Conventions
- Data-oriented, immutable, trees + hash indexes by default; UI is a pure projection of state.
- MVC folder structure; design tokens, no magic numbers; every component ships `#Preview`s.
- Correctness over speed; test-first for model/logic changes.

## References
- `menu.fulala.cz` + `stussysenik/fulala-live-menu` — the canonical TV-menu domain model (Convex-based).
