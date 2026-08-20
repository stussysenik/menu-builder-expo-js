# editor-history

## ADDED Requirements

### Requirement: Edits are commands on an immutable document
Every edit SHALL be represented as a `Command` value applied to the immutable `MenuCore` document to
produce a new document, with no in-place mutation of document state.

#### Scenario: Applying a command yields a new document
- **WHEN** a `moveNode` command is applied to a document
- **THEN** a new document value is produced with the node moved and the original document value
  unchanged

#### Scenario: Commands are pure and serializable
- **WHEN** a command is encoded to JSON and decoded back and applied to the same source document
- **THEN** the resulting document equals the document produced by applying the original command

### Requirement: Append-only command log as source of truth
The editor SHALL record applied commands in an append-only log with stable, ordered command ids, and
the current document SHALL be derivable from a base document plus the log.

#### Scenario: Document derives from the log
- **WHEN** the log of commands is replayed from the base document
- **THEN** the resulting document equals the current in-memory document

#### Scenario: Command ids are stable and ordered
- **WHEN** commands are appended over an editing session
- **THEN** each command has a unique id and the log preserves application order across save/reload

### Requirement: Infinite, persisted undo and redo
The editor SHALL provide undo and redo by moving a cursor along the command log, default-enabled, with
history persisted in the document package so it survives app restarts.

#### Scenario: Undo then redo restores state
- **WHEN** the user applies three commands, undoes twice, then redoes once
- **THEN** the document reflects exactly the first two commands applied

#### Scenario: History survives reload
- **WHEN** a document with command history is saved, closed, and reopened
- **THEN** the user can still undo prior commands from before the save

### Requirement: The undo log is the sync stream
The command log SHALL be the single structure used both for undo/redo and for synchronization, such
that the foundation's durable mutation queue is satisfied by replaying this log rather than a separate
queue.

#### Scenario: One log feeds both undo and sync
- **WHEN** a command is appended during editing
- **THEN** it is available to undo locally and is the same record enqueued for sync to Convex
