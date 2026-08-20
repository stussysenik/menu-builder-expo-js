# editor-interaction

## ADDED Requirements

### Requirement: Single active interaction mode
The editor SHALL be in exactly one interaction mode at a time — Placing, Browsing, Selected, Dragging,
Resizing, or TextEditing — and every user gesture SHALL be interpreted by the active mode.

#### Scenario: Selecting a node enters Selected
- **WHEN** the editor is Browsing and the user taps a node
- **THEN** the editor enters Selected with that node selected and the inspector for it shown

#### Scenario: Deselecting returns to Browsing
- **WHEN** the editor is Selected and the user taps empty canvas
- **THEN** the editor returns to Browsing with no selection

### Requirement: Snapped dragging with guides
Dragging and resizing SHALL resolve positions through the `MenuCore` snap solver, present live guides at
captured edges, and commit the snapped result as a command on release.

#### Scenario: Drag snaps to a guide
- **WHEN** the user drags a node near an aligned edge within the snap threshold
- **THEN** a guide is shown at that edge and on release the node is committed at the snapped position
  via a single move command

#### Scenario: Resize is snapped and committed
- **WHEN** the user drags a resize handle and releases
- **THEN** the new size is snap-resolved and committed as one resize command

### Requirement: Placing inserts nodes
With an insert tool armed (Placing), a canvas tap SHALL place a new node at the tapped, snap-resolved
position and record an insert command.

#### Scenario: Tap places a node
- **WHEN** the editor is Placing and the user taps the canvas
- **THEN** a new node is inserted at the snapped tap location and the editor transitions to Selected on
  the new node

### Requirement: Inline text editing
TextEditing SHALL allow editing a node's text inline and commit the change as a command on confirm, or
discard on cancel.

#### Scenario: Edit and commit text
- **WHEN** the user double-taps a node's text, types, and confirms
- **THEN** the text change is committed as one command and the editor returns to Selected

#### Scenario: Cancel discards text edit
- **WHEN** the user is TextEditing and cancels
- **THEN** no command is recorded and the node text is unchanged
