# component-catalog

## ADDED Requirements

### Requirement: In-app component catalog
The app SHALL include a Storybook-style catalog that lists every reusable UI component and renders each in its
distinct states in isolation, available from day one.

#### Scenario: Browse component states
- **WHEN** a developer opens the component catalog
- **THEN** each component is listed and can be viewed in its representative states without running the full app flow

### Requirement: Preview fixtures per component
Every reusable component SHALL ship with `#Preview` fixtures covering its primary and edge states, so it can be
iterated live in the Xcode canvas and surfaced in the catalog.

#### Scenario: Component previews render
- **WHEN** a component file is opened in Xcode
- **THEN** its previews render without crashing across the defined states
