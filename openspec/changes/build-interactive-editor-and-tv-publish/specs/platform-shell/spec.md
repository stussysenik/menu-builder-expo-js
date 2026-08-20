# platform-shell

## ADDED Requirements

### Requirement: SwiftUI multiplatform with a macOS destination
The app SHALL build as a SwiftUI multiplatform app with a macOS destination in addition to iOS/iPadOS,
sharing `MenuCore` and the view layer across platforms.

#### Scenario: macOS build runs the editor
- **WHEN** the app is built and run on macOS
- **THEN** the editor opens and operates on the same `MenuCore` document model as iOS

### Requirement: Mac-led affordances
On macOS the app SHALL provide desktop affordances — a menu bar with document and edit commands,
system open/save panels, and precise pointer interaction — while iOS provides touch-appropriate
equivalents.

#### Scenario: macOS uses native open/save
- **WHEN** the user opens or saves a document on macOS
- **THEN** the system open/save panel is used and undo/redo are available from the Edit menu

#### Scenario: iOS uses touch equivalents
- **WHEN** the user imports an image on iOS
- **THEN** a touch-appropriate picker is used in place of the desktop panel
