# canvas-devices

## ADDED Requirements

### Requirement: Data-driven device and aspect-ratio database
Canvas presets (size and aspect ratio) for print and screen targets SHALL be defined as data records, not
hardcoded constants, including at minimum US Letter, A4, and a portrait TV target of 1080×1920 (9:16). Adding a
new target SHALL be a data change, not a code change.

#### Scenario: Selecting a preset resizes the canvas
- **WHEN** the user selects the portrait TV (9:16, 1080×1920) preset
- **THEN** the canvas adopts those dimensions and aspect ratio

### Requirement: Zoom, scale, and pan
The canvas SHALL support smooth zoom, scale, and pan of the document, driven by the active device preset's
dimensions.

#### Scenario: Pinch to zoom
- **WHEN** the user pinches on the canvas
- **THEN** the document scales about the gesture focus and remains legible

### Requirement: Rendering performance budget
The canvas SHALL sustain 60fps on standard displays and 120fps on ProMotion for a typical menu, with no
main-thread layout stalls during edits, so the editor never feels laggy.

#### Scenario: Dragging a node stays smooth
- **WHEN** the user drags a node on a typical menu
- **THEN** only the affected node re-renders and the frame rate holds the budget

### Requirement: Portrait TV display constraints
The TV preset SHALL enforce single-page, non-scrolling, portrait layout constraints with a minimum legible text
size (24px at 1080×1920) so a TV menu always fits one screen.

#### Scenario: TV menu fits one screen
- **WHEN** a menu is projected to the portrait TV preset
- **THEN** content fits within one non-scrolling 1080×1920 page and text is at least the minimum size
