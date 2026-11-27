# menu-builder-expo-js

An iPad menu editor where the menu line is a value, not a text box.

**Reviewed 2026-11-27** · 2026-06-21 → 2026-08-20 · 2 commits

- **What it is** — Native SwiftUI iPad app with a UIKit-free SwiftPM core for model and layout solver
- **Focus** — Prices, leaders and details drifting when menus are edited as free text
- **Learning outcome** — Compose one document, then emit both a print PDF and a 9:16 TV board
- **Innovation** — A snap solver treats `name · leader · price · detail` as one typed value, so both outputs come from the same immutable model
- **Build** — 60 days, 2 commits

## Screenshots / evidence

No captured visual surface — only app-icon and logo assets; no canvas capture

## Run

```bash
cd ~/.claude/mcp-servers/tldraw-live/widget && bun run dev
# canvas: http://localhost:3000  ·  relay: ws://localhost:4000
```

## Details

The folder name is historical; the app is Swift/SwiftUI, not Expo. `docs/design/` holds the statechart, wireframes and canvas runbook.
