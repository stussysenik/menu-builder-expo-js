# Live design canvas (tldraw)

How to run the real-time tldraw canvas that Claude draws into. Use this when you
want shapes to appear **live in a browser** as the agent works (statecharts,
wireframes, flow sketches).

## Mental model — there are TWO tldraw integrations, don't mix them

| | `tldraw-live` (this doc) | `tldraw-files` |
|---|---|---|
| What | Real-time canvas in a browser | Edits `.tldr` files on disk |
| Transport | WebSocket relay on `:4000` | Reads/writes files |
| You see it | Live, as the agent draws | Only when you open the file |
| Base location | `~/.claude/mcp-servers/tldraw-live/` | `~/tldraw-files/` |
| Needs a server running? | **Yes — the widget (below)** | No |

```
Claude  ──stdio──►  tldraw-live MCP  ──WebSocket :4000──►  widget (browser canvas :3000)
(client)            (auto-started by Claude)               ◄── YOU start this ──
```

The MCP server is launched automatically by Claude Code (configured in
`~/.claude.json`). The piece you have to turn on yourself is the **widget**: the
browser canvas plus its `:4000` relay. Without it, every live tool call fails
with `WebSocket connection to ws://localhost:4000 failed`.

## Turning it on

```bash
cd ~/.claude/mcp-servers/tldraw-live/widget
bun run dev
```

This starts two things concurrently:

- **Vite canvas** → http://localhost:3000  ← open this in a browser
- **WS relay** → `ws://localhost:4000`     ← the MCP connects here

Leave it running. Then open the canvas URL. When the agent draws, shapes appear
instantly. A healthy startup log looks like:

```
[0]   VITE v6.4.1 ready ...  ➜  Local: http://localhost:3000/
[1] [ws] server listening on ws://localhost:4000
[1] [ws] client connected (1 total)   ← the MCP attached
```

## Verifying the link

Ask Claude to draw a test shape, or check the ports yourself:

```bash
lsof -nP -iTCP:4000 -sTCP:LISTEN    # relay must be listening
```

If `:4000` is listening and the widget log shows `client connected`, the pipe is
live end-to-end.

## Gotcha: port 3000 collision

Vite is pinned to `:3000` (`widget/vite.config.ts`). If another dev server (e.g. a
Next.js app) already holds `:3000`, Vite quietly falls back to IPv6 `[::1]:3000`
while the other app keeps IPv4 `*:3000` — so `http://localhost:3000` becomes a
coin-flip between the two apps. The `:4000` relay is unaffected, so the agent can
still draw; you just might open the wrong page.

Fixes, pick one:
- Stop the other server on `:3000`, or
- Run the widget on another port: `bun run dev` after editing
  `widget/vite.config.ts` `server.port`, or set it inline if supported.

The relay port can be overridden too if `:4000` is ever taken — set `WS_PORT` for
the widget **and** `TLDRAW_WS_URL` for the MCP (in `~/.claude.json`) to match.

## Available live tools

`create_shape`, `update_shape`, `delete_shapes`, `connect_shapes`, `create_frame`,
`create_flowchart`, `get_snapshot`, `zoom_to_fit`, `clear_canvas`.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `WebSocket ... :4000 failed` | Widget not running | Start the widget (above) |
| Canvas page blank / wrong app | `:3000` taken by another server | See port-collision section |
| Shapes created but not visible | Browser tab not on the widget, or stale | Reload the canvas tab; run `zoom_to_fit` |
| Want a saved `.tldr` instead | You used the wrong integration | Use `tldraw-files`, not `tldraw-live` |

## Upstream

Widget + MCP source: `~/.claude.git`-tracked clone of
[`dpunj/tldraw-mcp`](https://github.com/dpunj/tldraw-mcp). See its `README.md` for
internals.
