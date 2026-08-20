# data-inspector

## ADDED Requirements

### Requirement: Read-only localhost inspector bridge
The app SHALL expose the current document and command log over a local-only bridge for a read-only web
inspector, modeled on the existing tldraw-live localhost widget, and the bridge SHALL never accept
writes to document state.

#### Scenario: Inspector receives current state
- **WHEN** the inspector connects to the local bridge
- **THEN** it receives the current document tree and the command log

#### Scenario: Inspector cannot mutate the document
- **WHEN** any message is sent to the bridge attempting to change document state
- **THEN** the document is unchanged and the app remains the only writer

### Requirement: Document tree and history visualization
The inspector SHALL render the document as a node tree and the command log as an ordered history
timeline.

#### Scenario: Tree and timeline render
- **WHEN** a document with multiple nodes and several logged commands is inspected
- **THEN** the inspector shows the node hierarchy and the commands in application order

### Requirement: Time-travel scrubbing
The inspector SHALL let the user scrub to any point in the command log and view the document as derived
at that point, without altering the live document.

#### Scenario: Scrub to an earlier point
- **WHEN** the user scrubs the timeline to an earlier command
- **THEN** the inspector shows the document state as of that command and the live document is unaffected
