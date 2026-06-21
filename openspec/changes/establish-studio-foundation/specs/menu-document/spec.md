# menu-document

## ADDED Requirements

### Requirement: Restaurant domain model
The document model SHALL represent a menu as a tree of categories containing items, where each item
carries tri-lingual names, quantity-based price tiers, allergen codes, and display flags drawn from the
restaurant domain (per the fulala reference).

#### Scenario: Item with price tiers and languages
- **WHEN** a menu item is created with a primary name, a Chinese name, an English name, and price tiers `[{quantity: 6, price: 189}, {quantity: 12, price: 363}]`
- **THEN** the model preserves all three names and both price tiers in order

#### Scenario: Draft items are gated from display
- **WHEN** an item has `readyForDisplay = false`
- **THEN** any display/TV projection of the document excludes that item

### Requirement: O(1) node lookup
The model SHALL expose a hash index mapping each node id to its node so lookup, hit-testing, and selection
are constant-time rather than linear scans.

#### Scenario: Lookup by id
- **WHEN** the document contains many nodes and a node id is queried
- **THEN** the node is returned without scanning the full collection

### Requirement: Pure, serializable value model
The model SHALL remain a pure value type with no UI framework imports and SHALL round-trip losslessly through JSON.

#### Scenario: JSON round-trip
- **WHEN** a document is encoded to JSON and decoded back
- **THEN** the decoded document equals the original
