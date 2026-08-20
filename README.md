# MenuBuilder

Native iPad app for designing restaurant menus where the **menu line** is
first-class (name · leader · price · detail) — not just a text box. One document
renders to both a print PDF and a 9:16 TV board.

> The directory is named `menu-builder-expo-js` for historical reasons; the app is
> **native Swift/SwiftUI**, not Expo/web.

## Structure

| Path | What |
|---|---|
| `MenuCore/` | Pure-value core (SwiftPM, no UIKit): model, snap/layout solver. Unit-tested. |
| `MenuBuilder/` | iPad app: design tokens, canvas + node views, controllers. |
| `docs/design/` | Design references — statechart, wireframes, this canvas runbook. |

The architectural stance — UI as a pure projection of an immutable model, with
orthogonal Auth/Sync regions — is captured in
[`docs/design/menu-builder-statechart.tldr`](docs/design/menu-builder-statechart.tldr).

## Live design canvas (tldraw)

Design work uses a real-time tldraw canvas the agent can draw into. To run it
(start the widget so `localhost:4000` comes up), see:

➡️ **[docs/design/tldraw-live-canvas.md](docs/design/tldraw-live-canvas.md)**

Quick start:

```bash
cd ~/.claude/mcp-servers/tldraw-live/widget && bun run dev
# canvas: http://localhost:3000  ·  relay: ws://localhost:4000
```
