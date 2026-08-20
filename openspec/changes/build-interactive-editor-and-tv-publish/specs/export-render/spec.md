# export-render

## ADDED Requirements

### Requirement: One render-spec, many rasterizers
`MenuCore` SHALL compute a single render-spec (resolved geometry, type, and slot bindings) from the
document, and all outputs — print PDF, high-resolution image, and the web TV route — SHALL be produced
from that one render-spec rather than divergent layout code.

#### Scenario: PDF and image agree
- **WHEN** the same document is exported to PDF and to image
- **THEN** both are painted from the same render-spec and place elements at the same resolved positions

### Requirement: Print PDF and high-resolution image export
The app SHALL export a vector print PDF (CoreGraphics, with real text) and a high-resolution raster
image at the active device-preset scale.

#### Scenario: PDF carries selectable text
- **WHEN** a menu is exported to PDF
- **THEN** the PDF contains vector, selectable text rather than rasterized text

#### Scenario: TV image matches preset
- **WHEN** a board is exported to image under the TV 9:16 preset
- **THEN** the image is produced at 1080×1920 portrait

### Requirement: Watermark default-on at a single chokepoint
A watermark SHALL be applied as the final compositing pass in the single render chokepoint shared by all
rasterizers, SHALL be enabled by default, and SHALL be removable only when a StoreKit entitlement is
present; it SHALL NOT be stored as a document field.

#### Scenario: Unlicensed output is watermarked
- **WHEN** any export or render runs without the removal entitlement
- **THEN** the output includes the watermark

#### Scenario: Editing cannot strip the watermark
- **WHEN** a user edits the document in any way without the entitlement
- **THEN** subsequent exports still include the watermark because it is not a document field

#### Scenario: Entitlement removes the watermark
- **WHEN** the removal entitlement is present
- **THEN** exports and renders omit the watermark
