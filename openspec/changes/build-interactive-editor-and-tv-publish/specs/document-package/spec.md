# document-package

## ADDED Requirements

### Requirement: Open file-wrapper package format
A document SHALL be stored as a `.menu` file-wrapper package containing the document and command log as
plain JSON and a folder of copied-in image assets, so the data is human-readable and not an opaque blob.

#### Scenario: Package contents are plain JSON
- **WHEN** a saved `.menu` package is opened on disk
- **THEN** it contains a readable `document.json` and `log.json` and an `images/` folder

#### Scenario: Round-trip preserves the document
- **WHEN** a document with history is saved to a package and reloaded
- **THEN** the loaded document and command log equal what was saved

### Requirement: Images copied into the package at import
On image import the app SHALL copy the image bytes into the package and reference them by package-local
id, using a security-scoped bookmark only at the moment of import, so documents are portable and do not
depend on external file paths.

#### Scenario: Imported image is self-contained
- **WHEN** the user imports an external image and then moves the original file away
- **THEN** the document still renders the image from the copy inside the package

### Requirement: Versioned schema with pure migrations
The package SHALL carry a `schemaVersion`, and loading an older version SHALL apply pure migration
functions to bring it to the current version without data loss.

#### Scenario: Older document migrates forward
- **WHEN** a package with an older `schemaVersion` is opened
- **THEN** pure migrations upgrade it to the current schema and the document loads successfully
