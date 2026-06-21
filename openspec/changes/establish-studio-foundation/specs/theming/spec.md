# theming

## ADDED Requirements

### Requirement: Bring-your-own brand colors
A restaurant SHALL be able to supply its own brand colors, from which the app derives a coherent palette
(surface, ink, accent, hairline) applied across the menu and editor chrome.

#### Scenario: Brand color propagates
- **WHEN** a user sets a brand accent color
- **THEN** the derived palette updates and the change is reflected wherever the accent is used

### Requirement: Light-theme-first default
The app SHALL default to a light theme suited to printed-menu aesthetics.

#### Scenario: Launches in light theme
- **WHEN** the app launches with no prior preference
- **THEN** it presents the light theme

### Requirement: Default human app icon
The application icon SHALL depict a human/person figure by default.

#### Scenario: Icon shows a person
- **WHEN** the app is installed and viewed on the home screen
- **THEN** its icon depicts a human/person figure
