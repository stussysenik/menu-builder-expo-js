# Tasks — Build Interactive Editor and TV Publish

Ordered so the editor becomes usable early, then legible, then publishes to TV. The command log
(section 1) is the spine everything else hangs off; build it first and test-first.

## 1. Command log + immutable editing spine (prerequisite, test-first)
- [ ] 1.1 Define `Command` (closed enum) and `apply(command, to: Document) -> Document` as pure functions in `MenuCore`
- [ ] 1.2 Add an append-only log with stable, ordered command ids; derive current document by replay
- [ ] 1.3 Implement undo/redo as a log cursor; default-enabled
- [ ] 1.4 Make the log the sync record (absorb foundation task 4.5's mutation queue — one structure)
- [ ] 1.5 Tests: command purity, JSON round-trip of commands, replay equals live doc, undo/redo/cursor, save→reload history — `swift test` green

## 2. Interaction modes — the proper tools (Region B)
- [ ] 2.1 Model the six modes (Placing/Browsing/Selected/Dragging/Resizing/TextEditing); exactly one active
- [ ] 2.2 Wire selection + inspector show/hide on tap/deselect
- [ ] 2.3 Dragging/Resizing through the `MenuCore` snap solver with live guides; commit one command on release
- [ ] 2.4 Placing: armed insert tool; tap places a snapped node → Selected
- [ ] 2.5 TextEditing: inline edit, commit on confirm / discard on cancel
- [ ] 2.6 Haptics on grab and on snap capture
- [ ] 2.7 Verify tactile feel and 60/120fps on Mac + iPad sim (`flowdeck run`)

## 3. Document package (legible format)
- [ ] 3.1 `.menu` file-wrapper: `document.json` + `log.json` + `images/`
- [ ] 3.2 Image import copies bytes into the package; security-scoped bookmark only at import
- [ ] 3.3 `schemaVersion` + pure migration functions
- [ ] 3.4 Tests: package round-trip, self-contained image after original removed, older-version migration

## 4. Read-only web inspector (not a black box)
- [ ] 4.1 Local-only read-only bridge publishing document + log (tldraw-live widget pattern; reject writes)
- [ ] 4.2 Thin web app: node tree + command-log timeline
- [ ] 4.3 Time-travel scrubbing renders derived state without touching the live document
- [ ] 4.4 Verify bridge refuses document mutations

## 5. Platform shell — Mac-led multiplatform
- [ ] 5.1 Add macOS destination; share `MenuCore` + views
- [ ] 5.2 Mac menu bar (document + Edit/undo-redo commands), `NSOpenPanel`/save panel, precise pointer
- [ ] 5.3 iOS touch equivalents (pickers) behind the same intents
- [ ] 5.4 `flowdeck build` green on macOS and iOS destinations

## 6. Export + watermark chokepoint
- [ ] 6.1 `MenuCore` render-spec extraction from the document (resolved geometry/type/slot bindings)
- [ ] 6.2 PDF exporter (CoreGraphics, vector text) and image exporter (`ImageRenderer`, preset scale)
- [ ] 6.3 Single render chokepoint; watermark as final pass, default on
- [ ] 6.4 StoreKit entitlement gate removes the watermark; watermark is NOT a document field
- [ ] 6.5 Tests: PDF text is selectable, TV image is 1080×1920, watermark present unlicensed, absent with entitlement, unstrippable by editing

## 7. TV publish to Convex (north star)
- [ ] 7.1 Template elements bind to data slots (`info`, `dumplings`, `noodles`, …)
- [ ] 7.2 Publish pushes render-spec + bound slot data to Convex (foundation client)
- [ ] 7.3 Web TV render route consumes published render-spec + live Convex data; portrait 9:16 single non-scrolling page; watermark via the shared chokepoint (ref `stussysenik/fulala-live-menu`)
- [ ] 7.4 End-to-end: edit a price in the app → `menu.fulala.cz/tv-dumplings` reflects it live
- [ ] 7.5 Decide (at apply time) whether the route lives in this repo or `fulala-live-menu`; the published JSON contract is identical either way

## Validation
- [ ] `swift test` green for all `MenuCore` changes (sections 1, 3, 6)
- [ ] `flowdeck build` + `flowdeck run` green on macOS and iOS; manual tactile + offline-edit + undo check
- [ ] Inspector verified read-only; live TV update demonstrated against real Convex data
- [ ] `openspec validate build-interactive-editor-and-tv-publish --strict` passes
