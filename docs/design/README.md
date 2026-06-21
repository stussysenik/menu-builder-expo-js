# Design artifacts

Versioned design docs for MenuBuilder. These live **outside** the Xcode-compiled
tree (`MenuBuilder/MenuBuilder/**` is a fileSystemSynchronized group, so anything
there would be pulled into the app target). Keep diagrams and design notes here.

## `menu-builder-statechart.tldr`

A [tldraw](https://tldraw.com) canvas: the current architectural stance plus the
deterministic **view statechart** — every view configuration the app can reach,
modeled as independent concurrent regions (App Shell · Editor Mode · Sync · Auth)
rather than a flat list of screens. Includes motion-intent notes per transition.

**Open it:** drag the `.tldr` onto <https://tldraw.com>, or use the tldraw
desktop app / the tldraw VS Code extension (`.tldr` files render as a live canvas
in-editor).

**Agent editing:** this file is the single source of truth. The tldraw MCP server
edits it through a symlink at `~/tldraw-files/menu-builder-statechart.tldr` →
this file, so changes the agent makes land here in the repo, and changes you make
here (saved from any tldraw editor) are visible to the agent on next read.
