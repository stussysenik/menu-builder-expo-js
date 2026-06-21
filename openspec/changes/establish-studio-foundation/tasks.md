# Tasks — Establish Studio Foundation

Ordered for user-visible progress. Convex sync is the priority capability; the model evolution and the
lag fix are quick prerequisites that unblock it and address the live performance complaint.

## 1. Menu domain model (prerequisite, test-first)
- [ ] 1.1 Evolve `MenuCore` to a category→item tree with tri-lingual names, `priceTiers`, allergens, and `readyForDisplay`
- [ ] 1.2 Add an `id → node` hash index for O(1) lookup/hit-testing
- [ ] 1.3 Update `sampleLunch` + add a fulala-style tri-lingual sample; keep JSON round-trip green
- [ ] 1.4 Tests: tree integrity, index lookup, `readyForDisplay` gating, JSON round-trip — `swift test` green

## 2. Performance: kill the lag (addresses reported jank)
- [ ] 2.1 Replace `GeometryReader`+`scaleEffect` canvas with a single transform; `drawingGroup()` the paper layer
- [ ] 2.2 Scope observation so only the edited node re-renders; stable `ForEach` identity
- [ ] 2.3 Verify smooth drag/zoom on iPad sim (60/120fps budget) via `flowdeck run`

## 3. Canvas + device database
- [ ] 3.1 Add a `DevicePreset` data table (US Letter, A4, TV 9:16 1080×1920 portrait, +extensible)
- [ ] 3.2 Drive canvas size/scale/zoom/pan from the active preset
- [ ] 3.3 Enforce TV portrait single-page, min-24px constraints
- [ ] 3.4 Catalog preview of presets

## 4. Convex sync (PRIORITY)
- [ ] 4.1 Add `ConvexMobile` via SwiftPM; define the Convex schema (restaurants, categories, menuItems) with `by_org` indexes
- [ ] 4.2 Wrap every query/mutation to scope by `restaurantId` (application-level tenancy)
- [ ] 4.3 Wire Clerk OIDC; map one restaurant = one org; token carries `restaurantId`
- [ ] 4.4 SwiftData local mirror of the document; editor reads/writes the mirror
- [ ] 4.5 Durable mutation queue; replay on reconnect; LWW-per-field by timestamp
- [ ] 4.6 Live subscriptions update the UI
- [ ] 4.7 Tests: tenant isolation, offline edit + reconnect convergence

## 5. Theming + app icon
- [ ] 5.1 Derive palette from brand tokens; user sets brand accent
- [ ] 5.2 Confirm light-theme-first default
- [ ] 5.3 Default human/person app icon asset

## 6. Component catalog ("Storybook")
- [ ] 6.1 Catalog screen listing components and their states
- [ ] 6.2 Ensure `#Preview` fixtures cover primary + edge states per component
- [ ] 6.3 Catalog reachable in a debug/dev entry point

## Validation
- [ ] `swift test` green for all `MenuCore` changes
- [ ] `flowdeck build` + `flowdeck run` green; manual smoothness + offline-edit check
- [ ] `openspec validate establish-studio-foundation --strict` passes
